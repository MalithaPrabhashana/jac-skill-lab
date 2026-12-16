impl instance -> int {
    return os.getpid();
}

impl ping -> int {
    return os.getpid();
}

impl upload(doc: File) -> File {
    return doc;
}

impl download(doc: File) -> str {
    return base64.b64encode(doc.read()).decode("ascii");
}
