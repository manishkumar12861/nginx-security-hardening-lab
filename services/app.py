import io
import json
import os

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

SERVICE_NAME = os.environ["SERVICE_NAME"]
PORT = int(os.environ["PORT"])
DEMO_FILES = os.getenv("DEMO_FILES", "0") == "1"


class Handler(SimpleHTTPRequestHandler):

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/srv/demo", **kwargs)

    def send_head(self):
        path = urlsplit(self.path).path

        if path in ("/", "/health"):
            body = json.dumps({
                "service": SERVICE_NAME,
                "status": "ok"
            }).encode()

            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()

            return io.BytesIO(body)

        if DEMO_FILES:
            return super().send_head()

        self.send_error(404)
        return None


if __name__ == "__main__":
    print(f"Starting {SERVICE_NAME} on port {PORT}", flush=True)
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
