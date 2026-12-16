"""The demo server: a ping each caller may call three times a minute, and files uploaded and read back.

It names no plugin: what counts the pings and what keeps the files is what jac.toml picks.
"""

import base64;

node Upload {
    has data: File,
        name: str;
}

obj Download {
    has name: str,
        ctype: str,
        size: int,
        content: str;
}

@limit(3, per=60.0)
def:pub ping -> str;

def:pub upload(data: File, name: str) -> File;

def:pub download(data: File, name: str = "") -> Download;
