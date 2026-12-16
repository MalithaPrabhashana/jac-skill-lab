impl hello(name: str) -> str {
    return "hello " + name;
}

impl upload(doc: File) -> File {
    return doc;
}

impl download(doc: File) -> str {
    return doc.read().decode("utf-8");
}
