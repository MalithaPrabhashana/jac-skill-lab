"""The sandbox's only way out: forwards OpenAI-style chat calls to one upstream model.

Containers on the internal network see http://jsl-llm:8080/v1 and hold a dummy key. This process
adds the real key, forces the model to UPSTREAM_MODEL whatever the caller asked for, and refuses
every other path, so a student cannot use it to read anything else.
"""
import json, os, sys, urllib.error, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

UPSTREAM = os.environ["UPSTREAM_URL"].rstrip("/")      # e.g. https://api.together.xyz/v1
MODEL = os.environ["UPSTREAM_MODEL"]
KEY = os.environ["UPSTREAM_KEY"]
MAX_TOKENS = int(os.environ.get("MAX_TOKENS", "2000"))
ALLOWED = {"/v1/chat/completions", "/chat/completions"}


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body, ctype="application/json"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path in ("/v1/models", "/models"):
            self._send(200, json.dumps({"object": "list", "data": [{"id": MODEL, "object": "model"}]}).encode())
        else:
            self._send(404, b'{"error":{"message":"only chat completions are available here"}}')

    def do_POST(self):
        if self.path not in ALLOWED:
            self._send(404, b'{"error":{"message":"only chat completions are available here"}}')
            return
        try:
            payload = json.loads(self.rfile.read(int(self.headers.get("Content-Length", "0"))))
        except ValueError:
            self._send(400, b'{"error":{"message":"bad json"}}')
            return
        payload["model"] = MODEL
        payload["stream"] = False                        # one answer per call keeps the proxy simple
        payload.pop("stream_options", None)
        cap = payload.get("max_tokens") or payload.pop("max_completion_tokens", None) or MAX_TOKENS
        payload["max_tokens"] = min(int(cap), MAX_TOKENS)
        req = urllib.request.Request(
            UPSTREAM + "/chat/completions", data=json.dumps(payload).encode(),
            headers={"Authorization": f"Bearer {KEY}", "Content-Type": "application/json",
                     "User-Agent": "llm-proxy/1.0"})
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                self._send(resp.status, resp.read())
        except urllib.error.HTTPError as e:
            self._send(e.code, e.read())
        except Exception as e:  # upstream unreachable
            self._send(502, json.dumps({"error": {"message": f"upstream failed: {type(e).__name__}"}}).encode())

    def log_message(self, fmt, *args):
        sys.stderr.write("%s %s\n" % (self.command, self.path))


ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
