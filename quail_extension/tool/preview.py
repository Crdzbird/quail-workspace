"""Serves build/web on port 8766 with the Content Security Policy the
extension's pages get (manifest.json, extension_pages), so a CSP problem
shows up in an ordinary browser tab (ADR 0027). Pass ?url= to choose the
address the popup encodes."""
import functools
import http.server
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent / "build" / "web"
CSP = json.loads((ROOT / "manifest.json").read_text())[
    "content_security_policy"]["extension_pages"]


class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Content-Security-Policy", CSP)
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


if __name__ == "__main__":
    http.server.ThreadingHTTPServer(
        ("127.0.0.1", 8766),
        functools.partial(Handler, directory=str(ROOT)),
    ).serve_forever()
