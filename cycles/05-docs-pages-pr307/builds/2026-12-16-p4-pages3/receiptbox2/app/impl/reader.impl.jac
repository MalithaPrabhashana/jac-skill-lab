impl photo_kind(head: bytes) -> str {
    if head.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if head.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl take_photo(path: str) -> File {
    if not os.path.isfile(path) {
        raise PhotoRefused(f"{path}: no such file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoRefused(
            f"{path} is {size / 1048576:.1f} MB: a photo may be at most 2 MB, so it was not read"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    kind = photo_kind(data[:8]);
    if not kind {
        raise PhotoRefused(f"{path} is not a PNG or JPEG photo, so it was not read");
    }
    return File(data, kind);
}

impl has_key -> bool {
    return bool(os.environ.get("OPENAI_API_KEY", "") or os.environ.get("JAC_LLM_KEY", ""));
}

impl check_key {
    if not has_key() and not os.environ.get("JAC_LLM_ADDRESS", "") {
        raise ModelUnusable("no API key: set OPENAI_API_KEY");
    }
}

impl model_trouble(e: Exception) -> str {
    text = str(e);
    if isinstance(e, CodecError) or "doesn't fit" in text or "declined" in text {
        return "the model's reply did not fit a receipt";
    }
    if "can't be reached" in text {
        return "no network: the model's API can't be reached";
    }
    if "answered 401" in text or "answered 403" in text {
        if not has_key() {
            return "no API key: set OPENAI_API_KEY";
        }
        return "a wrong API key: the model's API refused OPENAI_API_KEY";
    }
    if "answered 404" in text {
        return "the model's API has no such model: check the model setting (JAC_LLM_MODEL)";
    }
    status = re.search(r"answered (\d+)", text);
    if status is not None {
        return f"the model's API refused the request with status {status.group(1)}";
    }
    first = text.strip().splitlines()[0] if text.strip() else type(e).__name__;
    return f"the model could not be used: {first[:160]}";
}

impl read_photo(path: str) -> Reading {
    photo = take_photo(path);
    check_key();
    try {
        got = read_receipt(photo);
    } except (ByError, CodecError) as e {
        raise ModelUnusable(model_trouble(e));
    }
    try {
        date.fromisoformat(got.date);
    } except ValueError {
        raise ModelUnusable(f"the model's reply did not fit a receipt: '{got.date}' is not a date");
    }
    if not got.shop.strip() or not got.lines {
        raise PhotoRefused(
            f"{path} does not look like a shop receipt: the model found no shop or no lines"
        );
    }
    return got;
}
