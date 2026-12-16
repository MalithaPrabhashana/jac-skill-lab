impl use_model(name: str) {
    if name {
        reader = llm(model=name, max_output_retries=2);
    }
}

impl check_photo(path: str) -> Photo {
    if not os.path.isfile(path) {
        raise PhotoError(message=f"{path}: no such file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoError(
            message=f"{path} is {size / 1024 / 1024:.1f} MB: a photo may be 2 MB at most"
        );
    }
    try {
        with open(path, "rb") as f {
            data = f.read();
        }
    } except OSError as e {
        raise PhotoError(message=f"{path} can't be read: {e.strerror}");
    }
    ctype = "";
    if data.startswith(b"\x89PNG\r\n\x1a\n") {
        ctype = "image/png";
    } elif data.startswith(b"\xff\xd8\xff") {
        ctype = "image/jpeg";
    } else {
        raise PhotoError(message=f"{path} is not a PNG or JPEG picture");
    }
    return Photo(path=path, data=data, ctype=ctype);
}

impl read_photo(photo: Photo) -> ReadReceipt {
    got = read_receipt(File(photo.data, photo.ctype));
    if not got.is_receipt {
        raise PhotoError(message=f"{photo.path} does not look like a shop receipt");
    }
    try {
        date.fromisoformat(got.date);
    } except ValueError {
        raise ByError(
            f"read_receipt: the model's reply doesn't fit its result (the date '{got.date}' is not "
            f"YYYY-MM-DD)",
        );
    }
    if not got.shop.strip() {
        raise ByError("read_receipt: the model's reply doesn't fit its result (it names no shop)");
    }
    lines: list[ReadLine] = [];
    for l in got.lines {
        if not l.thing.strip() {
            continue;
        }
        if l.quantity <= 0 {
            l.quantity = 1.0;
        }
        if l.total <= 0 {
            l.total = round(l.quantity * l.unit_price, 2);
        }
        if l.unit_price <= 0 {
            l.unit_price = round(l.total / l.quantity, 2);
        }
        lines.append(l);
    }
    if not lines {
        raise PhotoError(message=f"{photo.path}: no lines bought could be read from it");
    }
    got.lines = lines;
    return got;
}
