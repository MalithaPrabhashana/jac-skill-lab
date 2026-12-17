impl ping -> str {
    return "pong";
}

impl upload(doc: File) -> File {
    return doc;
}

impl download(doc: File) -> str {
    return doc.read().decode("utf-8");
}
