impl ping -> int {
    return os.getpid();
}

impl upload(file: File, name: str) -> File {
    root.shared ++> Upload(name=name, file=file);
    return file;
}

impl download(file: File) -> str {
    return file.read().decode("utf-8");
}
