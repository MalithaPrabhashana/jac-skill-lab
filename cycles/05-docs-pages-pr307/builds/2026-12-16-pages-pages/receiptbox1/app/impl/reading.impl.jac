impl photo_kind(head: bytes) -> str {
    if head.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if head.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl open_photo(path: str) -> File {
    if not os.path.exists(path) {
        raise BadPhoto(f"{path}: there is no such file");
    }
    if not os.path.isfile(path) {
        raise BadPhoto(f"{path}: is not a file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise BadPhoto(
            f"{path}: is {size / (1024 * 1024):.1f} MB, larger than the 2 MB a photo may be"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    kind = photo_kind(data[:8]);
    if not kind {
        raise BadPhoto(f"{path}: is not a PNG or JPEG photo");
    }
    return File(data, kind);
}

impl use_reader(answerer: dyn By | None) {
    standin = answerer;
}

impl reader -> dyn By {
    if standin is not None {
        return standin;
    }
    return llm(max_output_retries=2);
}

impl read_receipt(scan: File, path: str) -> ReceiptIn {
    try {
        got = read_photo(scan);
    } except ByError as e {
        raise ModelTrouble(explain(str(e)));
    } except CodecError {
        raise ModelTrouble(explain("the model's reply doesn't fit its result"));
    }
    if not got.is_receipt {
        raise BadPhoto(f"{path}: the model sees no shop receipt in it");
    }
    return got.receipt;
}
