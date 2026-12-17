"""The test app's server: a rate-limited greeting, and files uploaded, listed and downloaded by name."""

node Upload {
    has name: str,
        doc: File;
}

@limit(3, per=60.0)
def:pub greet(name: str) -> str;

@accepts(most=1048576, kinds=["text/plain"])
def:pub upload(name: str, doc: File) -> str;

def:pub names -> list[str];

def:pub download(name: str) -> File;
