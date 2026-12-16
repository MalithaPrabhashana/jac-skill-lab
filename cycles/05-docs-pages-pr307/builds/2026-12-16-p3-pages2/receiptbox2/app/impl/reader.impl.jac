impl kind_of(data: bytes) -> str {
    if data.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if data.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl check_photo(path: str) -> Photo {
    if not os.path.exists(path) {
        raise Refused(f"{path}: no such file");
    }
    if os.path.isdir(path) {
        raise Refused(f"{path}: is a folder, not a photo");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise Refused(f"{path}: {size / 1048576:.1f} MB is too large; a photo may be 2 MB at most");
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = kind_of(data);
    if not ctype {
        raise Refused(f"{path}: not a PNG or JPEG photo");
    }
    return Photo(path=path, data=data, ctype=ctype, digest=hashlib.sha256(data).hexdigest());
}

impl plain_date(text: str) -> str {
    t = text.strip();
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", t) {
        return t;
    }
    return "";
}

impl to_bought(got: ReadReceipt) -> list[Bought] {
    lines: list[Bought] = [];
    for l in got.lines {
        if not l.thing.strip() {
            continue;
        }
        qty = l.quantity if l.quantity > 0 else 1.0;
        amount = cents_of(l.line_total);
        price = cents_of(l.unit_price);
        if price <= 0 and amount > 0 {
            price = int(round(amount / qty));
        }
        if amount <= 0 and price > 0 {
            amount = int(round(price * qty));
        }
        lines.append(
            Bought(thing=l.thing, category=l.category, qty=qty, price=price, amount=amount)
        );
    }
    return lines;
}

impl read_receipt(p: Photo) -> ReadReceipt {
    try {
        got = read_photo(File(p.data, p.ctype));
    } except ByError as e {
        raise ModelTrouble(model_trouble(str(e)));
    } except CodecError as e {
        raise ModelTrouble(model_trouble(f"CodecError: {e}"));
    }
    if not got.is_receipt or not got.shop.strip() {
        raise Refused(f"{p.path}: the model sees no shop receipt in this photo");
    }
    got.date = plain_date(got.date);
    return got;
}
