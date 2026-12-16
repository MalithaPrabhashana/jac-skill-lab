"""The demo server: a rate-limited ping, and files uploaded in pieces and downloaded, kept by the project's plugins."""

import base64;
import os;

@restspec(method=HTTPMethod.GET, path="/instance")
def:pub instance -> int;

@limit(3, per=60.0)
@restspec(method=HTTPMethod.GET, path="/ping")
def:pub ping -> int;

@accepts(most=8000000)
def:pub upload(doc: File) -> File;

@restspec(method=HTTPMethod.GET, path="/download")
def:pub download(doc: File) -> str;
