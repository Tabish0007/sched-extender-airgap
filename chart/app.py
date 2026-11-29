"""Minimal stand-in for the extender: passes every node and gives equal scores."""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'ok')

    def do_POST(self):
        args = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        names = args.get('NodeNames') or [n['metadata']['name'] for n in (args.get('Nodes') or {}).get('items', [])]
        if self.path == '/filter':
            body = {'NodeNames': names, 'FailedNodes': {}, 'Error': ''}
        else:
            body = [{'Host': n, 'Score': 5} for n in names]
        self.send_response(200)
        self.end_headers()
        self.wfile.write(json.dumps(body).encode())


HTTPServer(("", 8888), H).serve_forever()
