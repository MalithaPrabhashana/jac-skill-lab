impl photo_type(head: bytes) -> str {
    if head.startswith(b"\x89PNG\r\n\x1a\n") {
        return "image/png";
    }
    if head.startswith(b"\xff\xd8\xff") {
        return "image/jpeg";
    }
    return "";
}

impl photo_file(path: str) -> File {
    if not os.path.isfile(path) {
        raise PhotoProblem(f"{path}: there is no such file");
    }
    size = os.path.getsize(path);
    if size > MOST_BYTES {
        raise PhotoProblem(
            f"{path}: {size / 1048576:.1f} MB is too large; a photo may be 2 MB at most"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = photo_type(data[:8]);
    if ctype == "" {
        raise PhotoProblem(f"{path}: not a PNG or JPEG picture");
    }
    return File(data, ctype);
}

impl why(text: str, misfit: bool = False) -> str {
    if "doesn't fit" in text or misfit {
        return "its reply did not fit what was asked";
    }
    if "isn't set" in text or "didn't provide an API key" in text or "no API key" in text {
        return "no key: set OPENAI_API_KEY";
    }
    if "answered 401" in text or "answered 403" in text {
        return "a wrong key: the API refused OPENAI_API_KEY";
    }
    if "can't be reached" in text or "timed out" in text {
        return "no network: its API can't be reached";
    }
    if "answered 404" in text and "model" in text {
        return "the model is not one the API serves: set JAC_LLM_MODEL to another";
    }
    if "answered 429" in text {
        return "the API refused for its limits or quota";
    }
    first = text.strip().splitlines()[0] if text.strip() else "no reason given";
    return f"its API failed: {first[:160]}";
}

impl read_photo(scan: File) -> ReadReceipt {
    try {
        return read_receipt(scan);
    } except (ByError, CodecError) as e {
        raise ModelProblem(why(str(e), isinstance(e, CodecError)));
    }
}
