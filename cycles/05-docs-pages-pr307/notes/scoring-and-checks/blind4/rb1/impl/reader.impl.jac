impl photo_kind(head: bytes) -> str {
    if head.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if head.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl load_photo(path: str) -> Photo {
    if not os.path.exists(path) {
        raise PhotoError(f"{path}: no such file");
    }
    if not os.path.isfile(path) {
        raise PhotoError(f"{path}: not a file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoError(
            f"{path}: the photo is {size / 1048576.0:.1f} MB, and a photo may be 2 MB at most"
        );
    }
    with open(path, "rb") as f {
        data: bytes = f.read();
    }
    kind = photo_kind(data[:8]);
    if kind == "" {
        raise PhotoError(f"{path}: not a PNG or JPEG photo");
    }
    return Photo(path=path, image=File(data, kind), digest=hashlib.sha256(data).hexdigest());
}
