"""The demo server: a greeting limited to three calls a minute per caller, and an upload and a download of a file."""

@limit(3, per=60.0)
def:pub hello(name: str) -> str;

@accepts(most=8000000)
def:pub upload(doc: File) -> File;

def:pub download(doc: File) -> str;
