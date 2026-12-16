impl use_reader(answerer: dyn By) {
    READER = answerer;
}

impl photo_of(path: str) -> Photo {
    name = os.path.basename(path);
    if not os.path.exists(path) {
        raise BadPhoto(f"{path}: there is no such file");
    }
    if os.path.isdir(path) {
        raise BadPhoto(f"{path}: is a folder, not a photo");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise BadPhoto(
            f"{path}: is {size / (1024 * 1024):.1f} MB, and a photo may be 2 MB at most"
        );
    }
    try {
        with open(path, "rb") as f {
            data = f.read();
        }
    } except OSError as e {
        raise BadPhoto(f"{path}: can't be read ({e.strerror})");
    }
    ctype = "";
    if data.startswith(b"\x89PNG\r\n\x1a\n") {
        ctype = "image/png";
    } elif data.startswith(b"\xff\xd8\xff") {
        ctype = "image/jpeg";
    }
    if not ctype {
        raise BadPhoto(f"{path}: is not a PNG or JPEG photo");
    }
    return Photo(
        path=path, name=name, image=File(data, ctype), digest=hashlib.sha256(data).hexdigest()
    );
}

impl why(e: Exception) -> str {
    text = str(e);
    first = text.strip().split("\n")[0];
    key = os.environ.get("JAC_LLM_KEY", "") or os.environ.get("OPENAI_API_KEY", "");
    if isinstance(e, CodecError) or "doesn't fit" in text {
        return "the model's reply doesn't fit a receipt";
    }
    if "answered 401" in text or "answered 403" in text {
        if not key {
            return "no API key: set OPENAI_API_KEY";
        }
        return "the API key was refused: check OPENAI_API_KEY";
    }
    if "can't be reached" in text or "timed out" in text {
        return "the model can't be reached: no network, or the server is down";
    }
    if "answered 404" in text {
        found = re.search(r"model `?([^`'\" ]+)`? does not exist|model `([^`]+)`", text);
        if found is not None {
            return f"the model {found.group(1) or found.group(2)} isn't available: set another "
                f"with JAC_LLM_MODEL";
        }
        return "the model isn't available: set another with JAC_LLM_MODEL";
    }
    if "answered 429" in text {
        return "the model refused: too many requests, or the account has no credit left";
    }
    return f"the model can't be used: {first[:160]}";
}

impl read_receipt(photo: Photo) -> ReadReceipt {
    try {
        return read_photo(photo.image);
    } except ByError as e {
        raise ModelUnusable(why(e));
    } except CodecError as e {
        raise ModelUnusable(why(e));
    }
}

impl bought_of(receipt: ReadReceipt) -> list[Bought] {
    out: list[Bought] = [];
    for ln in receipt.lines {
        name = " ".join(ln.thing.split());
        if not name {
            continue;
        }
        qty = ln.qty if ln.qty > 0 else 1.0;
        amount = cents_of(ln.amount);
        price = cents_of(ln.price);
        if price <= 0 and amount > 0 {
            price = int(round(amount / qty));
        }
        if amount <= 0 and price > 0 {
            amount = int(round(price * qty));
        }
        out.append(Bought(thing=name, qty=qty, price=price, amount=amount, category=ln.category));
    }
    return out;
}

impl clean_date(date: str) -> str {
    text = date.strip();
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", text) {
        return text;
    }
    return "";
}
