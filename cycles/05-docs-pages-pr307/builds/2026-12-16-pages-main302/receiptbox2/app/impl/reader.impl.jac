impl photo_kind(head: bytes) -> str {
    if head.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if head.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl check_photo(path: str) -> File {
    if not os.path.exists(path) {
        raise PhotoRefused(f"{path}: no such file");
    }
    if os.path.isdir(path) {
        raise PhotoRefused(f"{path}: is a folder, not a photo");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoRefused(
            f"{path}: {round(size / 1048576, 1)} MB is too large: a photo may be 2 MB at most"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    kind = photo_kind(data[0:8]);
    if kind == "" {
        raise PhotoRefused(f"{path}: not a PNG or JPEG photo");
    }
    return File(data, kind);
}

impl checked(read: ReadReceipt) -> ReadReceipt {
    if read.shop.strip() == "" {
        raise ModelFailed("the model's reply doesn't fit a receipt: it names no shop");
    }
    try {
        datetime.date.fromisoformat(read.date.strip());
    } except ValueError {
        raise ModelFailed(f"the model's reply doesn't fit a receipt: '{read.date}' is not a date");
    }
    read.date = read.date.strip();
    if not read.lines {
        raise ModelFailed("the model's reply doesn't fit a receipt: it has no lines");
    }
    for l in read.lines {
        if l.thing.strip() == "" or l.quantity <= 0 or l.price < 0 {
            raise ModelFailed(
                f"the model's reply doesn't fit a receipt: the line '{l.thing}' is not a purchase"
            );
        }
    }
    return read;
}

impl has_key -> bool {
    return os.environ.get("OPENAI_API_KEY", "") != "" or os.environ.get("JAC_LLM_KEY", "") != "";
}

impl local_server -> str {
    return os.environ.get("JAC_LLM_ADDRESS", "");
}

impl model_ready {
    if local_server() == "" and not has_key() {
        raise ModelFailed(
            "the model can't be used: no API key: set OPENAI_API_KEY, or JAC_LLM_ADDRESS for a "
            "local server",
        );
    }
}

impl explain(e: Exception) -> str {
    if isinstance(e, ModelFailed) {
        return str(e);
    }
    text = str(e);
    if isinstance(e, CodecError) or "doesn't fit" in text {
        return "the model's reply doesn't fit: it is not a receipt as asked for";
    }
    if "can't be reached" in text or "timed out" in text {
        where = local_server() or "OpenAI's API";
        return f"the model can't be used: no network: {where} can't be reached";
    }
    if "answered 401" in text or "answered 403" in text {
        if not has_key() {
            return "the model can't be used: no API key: set OPENAI_API_KEY";
        }
        return "the model can't be used: wrong key: the API refused the key in OPENAI_API_KEY";
    }
    if "answered 404" in text {
        named = re.search(r"model `([^`]+)`", text);
        model = f"'{named.group(1)}'" if named is not None else "named";
        return f"the model can't be used: the model {model} is not one the API serves "
            f"(JAC_LLM_MODEL names the model)";
    }
    if "answered 429" in text {
        return "the model can't be used: the API refused for too many requests or no quota left";
    }
    first = text.strip().split("\n")[0];
    return f"the model can't be used: {first}";
}

impl read_photo(photo: File) -> ReadReceipt {
    try {
        read = read_receipt(photo);
    } except (ByError, CodecError) as e {
        raise ModelFailed(explain(e));
    }
    return checked(read);
}
