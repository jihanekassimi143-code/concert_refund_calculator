import json
import os
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

BIN_PATH = os.environ.get("REFUND_BIN", "./concert_refund")
PORT = int(os.environ.get("PORT", "8080"))


class RefundHandler(BaseHTTPRequestHandler):
    def _send_json(self, status_code: int, payload: dict) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path in ("/", "/index.html"):
            try:
                with open("index.html", "rb") as f:
                    content = f.read()
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(content)))
                self.end_headers()
                self.wfile.write(content)
            except FileNotFoundError:
                self._send_json(404, {"error": "index.html not found"})
        elif self.path == "/health":
            self._send_json(200, {"status": "ok"})
        else:
            self._send_json(404, {"error": "Not found"})

    def do_POST(self) -> None:
        if self.path != "/calculate":
            self._send_json(404, {"error": "Not found"})
            return

        length = int(self.headers.get("Content-Length", "0"))
        raw_body = self.rfile.read(length)
        try:
            data = json.loads(raw_body.decode("utf-8"))
        except Exception:
            self._send_json(400, {"error": "Invalid JSON payload"})
            return

        price = str(data.get("price", "")).strip()
        days = str(data.get("days", "")).strip()
        age = str(data.get("age", "")).strip()
        method = str(data.get("method", "")).strip().lower()

        if not (price and days and age and method):
            self._send_json(400, {"error": "All four fields (price, days, age, method) are required"})
            return

        if not os.path.isfile(BIN_PATH):
            self._send_json(500, {"error": f"Binary not found at {BIN_PATH}"})
            return

        stdin_payload = f"{price}\n{days}\n{age}\n{method}\n"
        try:
            proc = subprocess.run(
                [BIN_PATH],
                input=stdin_payload,
                text=True,
                capture_output=True,
                timeout=5,
            )
        except Exception as exc:
            self._send_json(500, {"error": f"Failed to execute binary: {exc}"})
            return

        combined_output = (proc.stdout or "") + (proc.stderr or "")
        if proc.returncode != 0:
            self._send_json(
                400,
                {
                    "ok": False,
                    "exit_code": proc.returncode,
                    "output": combined_output.strip(),
                },
            )
            return

        self._send_json(
            200,
            {
                "ok": True,
                "exit_code": proc.returncode,
                "output": combined_output.strip(),
            },
        )

    def log_message(self, format: str, *args) -> None:
        return


if __name__ == "__main__":
    server = ThreadingHTTPServer(("0.0.0.0", PORT), RefundHandler)
    print(f"Serving concert refund calculator on http://0.0.0.0:{PORT}")
    server.serve_forever()