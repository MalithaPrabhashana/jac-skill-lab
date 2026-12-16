impl ping -> str {
    return "pong";
}

impl upload(data: File, name: str) -> File {
    root.shared ++> Upload(data=data, name=name);
    return data;
}

impl download(data: File, name: str = "") -> Download {
    return Download(
        name=name,
        ctype=data.ctype,
        size=data.size,
        content=base64.b64encode(data.read()).decode("ascii"),
    );
}
