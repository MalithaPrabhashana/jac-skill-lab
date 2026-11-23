#!/usr/bin/env python3
import http.server
import socketserver
import os

os.chdir(os.path.join(os.path.dirname(__file__), 'public'))

PORT = 8080

class MyHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-store, no-cache, must-revalidate')
        self.send_header('Access-Control-Allow-Origin', '*')
        super().end_headers()

with socketserver.TCPServer(("", PORT), MyHTTPRequestHandler) as httpd:
    print(f"Serving client on http://localhost:{PORT}")
    httpd.serve_forever()
