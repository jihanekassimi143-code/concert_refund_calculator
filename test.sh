#!/usr/bin/env sh
set -eu

BIN="./concert_refund"

assert_contains() {
    output="${1:-}"
    expected="${2:-}"
    name="${3:-unnamed}"
    case "$output" in
        *"$expected"*)
            ;;
        *)
            echo "FAIL [$name]: expected output to contain '$expected'"
            echo "Actual output:"
            echo "$output"
            exit 1
            ;;
    esac
}

run_pass() {
    name="${1:-unnamed}"
    input="${2:-}"
    set +e
    out=$(printf "%b" "$input" | "$BIN" 2>&1)
    rc=$?
    set -e
    if [ "$rc" -ne 0 ]; then
        echo "FAIL [$name]: expected exit code 0, got $rc"
        echo "Output: $out"
        exit 1
    fi
    echo "$out"
}

run_fail() {
    name="${1:-unnamed}"
    input="${2:-}"
    set +e
    out=$(printf "%b" "$input" | "$BIN" 2>&1)
    rc=$?
    set -e
    if [ "$rc" -eq 0 ]; then
        echo "FAIL [$name]: expected non-zero exit code, got 0"
        exit 1
    fi
}

# 1. Adult, card, >30 days (80% rate, $2.50 fee): 100 * 0.80 - 2.50 = 77.50
out=$(run_pass "adult_card_gt30" "100\n31\n25\ncard\n")
assert_contains "$out" "Refund Rate: 80%" "adult_card_gt30"
assert_contains "$out" 'Processing Fee: $2.50' "adult_card_gt30"
assert_contains "$out" 'Final Refund: $77.50' "adult_card_gt30"

# 2. Adult, cash, boundary 30 days (50% rate, $4.00 fee, floor): 100 * 0.50 - 4.00 = 46.00
out=$(run_pass "adult_cash_30" "100\n30\n30\ncash\n")
assert_contains "$out" "Refund Rate: 50%" "adult_cash_30"
assert_contains "$out" 'Processing Fee: $4.00' "adult_cash_30"
assert_contains "$out" 'Final Refund: $46.00' "adult_cash_30"

# 3. Cash rounding down to whole dollar: 50 * 0.50 - 4.00 = 21.00; 35 * 0.50 - 4.00 = 13.50 -> 13.00
out=$(run_pass "cash_floor_decimal" "35\n15\n40\ncash\n")
assert_contains "$out" "Refund Rate: 50%" "cash_floor_decimal"
assert_contains "$out" 'Processing Fee: $4.00' "cash_floor_decimal"
assert_contains "$out" 'Final Refund: $13.00' "cash_floor_decimal"

# 4. Youth (<18): +5% bonus and $0.00 fee on eligible refund: 100 * (20 + 5)% - 0 = 25.00
out=$(run_pass "youth_card_14" "100\n14\n16\ncard\n")
assert_contains "$out" "Refund Rate: 25%" "youth_card_14"
assert_contains "$out" 'Processing Fee: $0.00' "youth_card_14"
assert_contains "$out" 'Final Refund: $25.00' "youth_card_14"

# 5. Senior (>=60) at >30 days: 80% + 10% = 90%, card fee $2.50: 100 * 0.90 - 2.50 = 87.50
out=$(run_pass "senior_card_35" "100\n35\n65\ncard\n")
assert_contains "$out" "Refund Rate: 90%" "senior_card_35"
assert_contains "$out" 'Processing Fee: $2.50' "senior_card_35"
assert_contains "$out" 'Final Refund: $87.50' "senior_card_35"

# 6. Less than 8 days (7 days): 0% refund, $0.00 fee, $0.00 final refund even for senior/cash
out=$(run_pass "days_7_zero_refund" "100\n7\n65\ncash\n")
assert_contains "$out" "Refund Rate: 0%" "days_7_zero_refund"
assert_contains "$out" 'Processing Fee: $0.00' "days_7_zero_refund"
assert_contains "$out" 'Final Refund: $0.00' "days_7_zero_refund"

# 7. Fee exceeds gross refund -> clamped to $0.00: 10 * 0.20 = 2.00 - 2.50 -> 0.00
out=$(run_pass "fee_exceeds_gross" "10\n8\n20\ncard\n")
assert_contains "$out" "Refund Rate: 20%" "fee_exceeds_gross"
assert_contains "$out" 'Processing Fee: $2.50' "fee_exceeds_gross"
assert_contains "$out" 'Final Refund: $0.00' "fee_exceeds_gross"

# 8. Invalid inputs must exit non-zero
run_fail "neg_price" "-10\n20\n25\ncard\n"
run_fail "neg_days" "100\n-1\n25\ncard\n"
run_fail "invalid_age_high" "100\n20\n121\ncard\n"
run_fail "invalid_age_low" "100\n20\n-5\ncard\n"
run_fail "invalid_method" "100\n20\n25\npaypal\n"

echo "All tests passed!"