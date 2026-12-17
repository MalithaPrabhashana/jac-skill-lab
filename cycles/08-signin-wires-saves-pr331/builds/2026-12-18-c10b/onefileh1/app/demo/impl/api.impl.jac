impl greet(name: str) -> str {
    return "hello " + name;
}

impl upload(name: str, doc: File) -> str {
    root.shared ++> Upload(name=name, doc=doc);
    return doc.url();
}

impl names -> list[str] {
    return [u.name for u in [root.shared --> [?:Upload]]];
}

impl download(name: str) -> File {
    for u in [root.shared --> [?:Upload]] {
        if u.name == name {
            return u.doc;
        }
    }
    raise ValueError(f"no upload named {name}");
}
