impl check_photo(path: str) -> Photo {
    if not os.path.exists(path) {
        raise PhotoError(f"{path}: there is no such file");
    }
    if not os.path.isfile(path) {
        raise PhotoError(f"{path}: not a file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoError(
            f"{path}: {size / (1024 * 1024):.2f} MB, larger than the 2 MB a photo may be"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = "";
    if data[:8] == b"\x89PNG\r\n\x1a\n" {
        ctype = "image/png";
    } elif data[:3] == b"\xff\xd8\xff" {
        ctype = "image/jpeg";
    } else {
        raise PhotoError(f"{path}: not a PNG or JPEG photo; receiptbox reads only those");
    }
    return Photo(path=path, data=data, ctype=ctype, digest=hashlib.sha256(data).hexdigest());
}

impl read_with(answerer: dyn By | None) {
    STAND_IN = answerer;
}

impl answerer -> dyn By {
    if STAND_IN is not None {
        return STAND_IN;
    }
    return llm(model=MODEL, max_output_retries=2);
}

impl scan(photo: Photo) -> NewReceipt {
    try {
        found = read_receipt(File(photo.data, photo.ctype));
    } except ByError as e {
        raise model_error(e);
    }
    if not found.is_receipt or len(found.lines) == 0 {
        raise PhotoError(f"{photo.path}: no receipt could be read in this photo");
    }
    lines = [
        NewLine(thing=l.thing, quantity=l.quantity, price=l.price, category=l.category)
        for l in found.lines
        if l.thing.strip() != "" and l.quantity > 0 and l.price >= 0
    ];
    if found.shop.strip() == "" or not valid_date(found.date) or len(lines) != len(found.lines) {
        raise ModelError(
            kind="a reply that does not fit",
            detail=f"the model read {photo.path} without a shop, a date (YYYY-MM-DD) or a whole "
                f"line",
        );
    }
    return NewReceipt(
        shop=found.shop,
        date=found.date,
        lines=lines,
        photo=os.path.basename(photo.path),
        digest=photo.digest,
    );
}
