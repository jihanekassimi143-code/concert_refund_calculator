#!/usr/bin/env sh
set -eu

PORT="${PORT:-18080}"
BASE_URL="http://127.0.0.1:${PORT}"

if [ ! -x "./concert_refund" ]; then
    gcc -Wall -Wextra -Werror concert_refund.c -lm -o concert_refund
fi

PORT="$PORT" REFUND_BIN="./concert_refund" python3 server.py >/tmp/server.log 2>&1 &
SERVER_PID=$!

cleanup() {
    kill "$SERVER_PID" >/dev/null 2>&1 || true
    wait "$SERVER_PID" 2>/dev/null || true
}
trap cleanup EXIT

python3 - <<'PY'
import json
import os
import time
import urllib.error
import urllib.request

base_url = os.environ.get("BASE_URL", "http://127.0.0.1:18080")

for _ in range(30):
    try:
        with urllib.request.urlopen(f"{base_url}/health", timeout=1) as resp:
            if resp.status == 200:
                break
    except Exception:
        time.sleep(0.1)
else:
    raise SystemExit("FAIL: server did not become ready in time")

with urllib.request.urlopen(f"{base_url}/", timeout=5) as resp:
    assert resp.status == 200, f"Expected 200 on /, got {resp.status}"
    html = resp.read().decode("utf-8")
    assert "Concert Refund Calculator" in html, "Missing title in index.html"

req = urllib.request.Request(
    f"{base_url}/calculate",
    data=json.dumps({"price": "100", "days": "31", "age": "25", "method": "card"}).encode("utf-8"),
    headers={"Content-Type": "application/json"},
    method="POST",
)
with urllib.request.urlopen(req, timeout=5) as resp:
    assert resp.status == 200, f"Expected 200 on valid calculation, got {resp.status}"
    body = json.loads(resp.read().decode("utf-8"))
    assert body.get("ok") is True, f"Expected ok=True, got {body}"
    assert "Refund Rate: 80%" in body.get("output", ""), f"Unexpected output: {body}"
    assert "Final Refund: $77.50" in body.get("output", ""), f"Unexpected output: {body}"

bad_req = urllib.request.Request(
    f"{base_url}/calculate",
    data=json.dumps({"price": "-10", "days": "20", "age": "25", "method": "card"}).encode("utf-8"),
    headers={"Content-Type": "application/json"},
    method="POST",
)
try:
    urllib.request.urlopen(bad_req, timeout=5)
    raise SystemExit("FAIL: expected 400 on negative price")
except urllib.error.HTTPError as err:
    assert err.code == 400, f"Expected 400, got {err.code}"

print("All web tests passed!")
PY