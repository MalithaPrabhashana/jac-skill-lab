impl photo_type(data: bytes) -> str {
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
        raise PhotoRefused(f"{path}: there is no such file");
    }
    if not os.path.isfile(path) {
        raise PhotoRefused(f"{path}: is not a file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoRefused(f"{path}: is {size / 1048576:.1f} MB, and a photo may be 2 MB at most");
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = photo_type(data);
    if not ctype {
        raise PhotoRefused(f"{path}: is not a PNG or JPEG photo");
    }
    return Photo(path=path, image=File(data, ctype), digest=hashlib.sha256(data).hexdigest());
}

impl tidy(read: ReceiptRead) -> ReceiptRead {
    lines: list[LineRead] = [];
    for l in read.lines {
        name = " ".join(l.thing.split());
        if not name {
            continue;
        }
        quantity = l.quantity if l.quantity > 0 else 1.0;
        unit = l.unit_price if l.unit_price > 0 else round(l.amount / quantity, 2);
        amount = l.amount if l.amount > 0 else round(unit * quantity, 2);
        lines.append(
            LineRead(
                thing=name, quantity=quantity, unit_price=unit, amount=amount, category=l.category
            ),
        );
    }
    day = read.date.strip();
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", day) {
        day = "";
    } else {
        try {
            datetime.date.fromisoformat(day);
        } except ValueError {
            day = "";
        }
    }
    shop = " ".join(read.shop.split()) or "Unknown shop";
    return ReceiptRead(shop=shop, date=day, lines=lines);
}

impl read_photo(photo: Photo) -> ReceiptRead {
    try {
        return tidy(read_receipt(photo.image));
    } except (ByError, CodecError) as e {
        raise model_problem(e);
    }
}
