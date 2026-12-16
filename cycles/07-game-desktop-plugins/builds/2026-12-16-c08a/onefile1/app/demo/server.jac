"""The demo server: a rate-limited ping, and an upload and a download of text files, served by several instances at once."""

import os;

node Upload {
    has name: str,
        file: File;
}

@limit(3, per=60.0)
def:pub ping -> int;

@accepts(most=4000000, kinds=["text/plain"])
def:pub upload(file: File, name: str) -> File;

def:pub download(file: File) -> str;
