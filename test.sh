#!/usr/bin/env bash
set -e

echo "Compiling concert_refund.c..."
gcc -Wall -Wextra -o concert_refund concert_refund.c

run_test() {
    local name="$1"
    local price="$2"
    local days="$3"
    local expected="$4"

    local output
    output=$(printf "%s\n%s\n" "$price" "$days" | ./concert_refund)

    if echo "$output" | grep -q "Refund amount: $expected"; then
        echo "[PASS] $name"
    else
        echo "[FAIL] $name (expected 'Refund amount: $expected', got: $output)"
        exit 1
    fi
}

run_test "35 days -> 80% of 100 = 80.00" "100" "35" "80.00"
run_test "30 days -> 50% of 100 = 50.00" "100" "30" "50.00"
run_test "15 days -> 50% of 100 = 50.00" "100" "15" "50.00"
run_test "8 days -> 20% of 100 = 20.00" "100" "8" "20.00"
run_test "5 days -> 0% of 100 = 0.00" "100" "5" "0.00"
run_test "0 days -> 0% of 100 = 0.00" "100" "0" "0.00"

echo "All tests passed!"