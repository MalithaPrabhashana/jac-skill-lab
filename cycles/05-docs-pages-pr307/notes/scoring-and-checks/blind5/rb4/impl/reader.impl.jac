impl check_photo(path: str) -> Photo {
    if not os.path.exists(path) {
        raise PhotoError(text=f"{path}: no such file");
    }
    if not os.path.isfile(path) {
        raise PhotoError(text=f"{path}: not a file");
    }
    size = os.path.getsize(path);
    if size > MAX_BYTES {
        mb = size / (1024 * 1024);
        raise PhotoError(
            text=f"{path}: {size} bytes ({mb:.1f} MB) is larger than the 2 MB a photo may be; "
                f"nothing was sent to the model",
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = "";
    if data.startswith(b"\x89PNG\r\n\x1a\n") {
        ctype = "image/png";
    } elif data.startswith(b"\xff\xd8\xff") {
        ctype = "image/jpeg";
    }
    if not ctype {
        raise PhotoError(text=f"{path}: not a PNG or JPEG photo; nothing was sent to the model");
    }
    return Photo(path=path, data=data, ctype=ctype, digest=hashlib.sha256(data).hexdigest());
}

impl read_photo(p: Photo) -> Reading {
    return read_receipt(File(p.data, p.ctype));
}
