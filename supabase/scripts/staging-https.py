"""Loopback-only HTTPS frontend for the private staging stack."""

from http.client import HTTPConnection
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit
import ssl
import sys


class Proxy(BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass  # Auth callback URLs and request headers must not be logged.

    def forward(self):
        path = urlsplit(self.path)
        if (
            path.scheme
            or path.netloc
            or not path.path.startswith(("/auth/v1/", "/rest/v1/", "/storage/v1/"))
            or path.path.startswith("/auth/v1/admin/")
        ):
            self.send_error(404)
            return
        length = int(self.headers.get("Content-Length", "0"))
        if length < 0 or length > 2 * 1024 * 1024 or self.headers.get("Transfer-Encoding"):
            self.send_error(413)
            return
        headers = {
            name: value
            for name, value in self.headers.items()
            if name.lower() in {
                "accept", "apikey", "authorization", "content-type", "content-length",
                "prefer", "range", "x-client-info", "x-upsert", "cache-control",
                "accept-profile", "content-profile", "x-supabase-api-version",
            }
        }
        connection = HTTPConnection("127.0.0.1", 55321, timeout=20)
        try:
            connection.request(self.command, self.path, self.rfile.read(length), headers)
            result = connection.getresponse()
            body = result.read(8 * 1024 * 1024 + 1)
            if len(body) > 8 * 1024 * 1024:
                self.send_error(502)
                return
            self.send_response(result.status)
            for name, value in result.getheaders():
                if name.lower() in {"transfer-encoding", "connection", "content-length", "server", "date"}:
                    continue
                if name.lower() == "location":
                    value = value.replace("http://127.0.0.1:55321/", "https://127.0.0.1:55331/", 1)
                self.send_header(name, value)
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        except OSError:
            self.send_error(502)
        finally:
            connection.close()

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = forward


if __name__ == "__main__":
    directory = Path(sys.argv[1])
    listener = ThreadingHTTPServer(("127.0.0.1", 55331), Proxy)
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.minimum_version = ssl.TLSVersion.TLSv1_2
    context.load_cert_chain(directory / "server.pem", directory / "server-key.pem")
    listener.socket = context.wrap_socket(listener.socket, server_side=True)
    print("Private staging HTTPS ready on 127.0.0.1:55331", flush=True)
    listener.serve_forever()
