impl photo_kind(data: bytes) -> str {
    if data[0:8] == b"\x89PNG\r\n\x1a\n" {
        return "image/png";
    }
    if data[0:3] == b"\xff\xd8\xff" {
        return "image/jpeg";
    }
    return "";
}

impl check_photo(path: str) -> Photo {
    if not os.path.exists(path) {
        raise BadPhoto(f"{path}: there is no such file");
    }
    if not os.path.isfile(path) {
        raise BadPhoto(f"{path}: is not a file");
    }
    size = os.path.getsize(path);
    if size > MAX_BYTES {
        raise BadPhoto(
            f"{path}: is {round(size / 1048576, 1)} MB, larger than the 2 MB a photo may be"
        );
    }
    with open(path, "rb") as f {
        data = f.read();
    }
    ctype = photo_kind(data);
    if ctype == "" {
        raise BadPhoto(f"{path}: is not a PNG or JPEG picture");
    }
    return Photo(path=path, data=data, ctype=ctype, digest=hashlib.sha256(data).hexdigest());
}

impl key_problem -> str {
    if os.environ.get("JAC_LLM_ADDRESS", "").strip() not in ["", "https://api.openai.com/v1"] {
        return "";
    }
    if os.environ.get("OPENAI_API_KEY", "").strip() == ""
        and os.environ.get("JAC_LLM_KEY", "").strip() == ""
    {
        return "no key: OPENAI_API_KEY is not set";
    }
    return "";
}

impl model_problem(e: Exception) -> str {
    if isinstance(e, CodecError) {
        return "a reply that does not fit: the model's answer was not a receipt";
    }
    text = str(e);
    if isinstance(e, ModelUnusable) {
        return e.why;
    }
    if "can't be reached" in text {
        reason = text.split("can't be reached:", 1)[-1].strip();
        return f"no network: the model's server can't be reached ({reason})";
    }
    if "doesn't fit" in text {
        return "a reply that does not fit: the model's answer was not a receipt";
    }
    if "isn't set" in text {
        return "no key: OPENAI_API_KEY is not set";
    }
    m = re.search(r"answered ([0-9]+):", text);
    if m is None {
        return "the model could not be used: " + text.strip().splitlines()[0]
            if text.strip()
            else "the model could not be used";
    }
    status = int(m.group(1));
    detail = "";
    try {
        body = json.loads(text.split(":", 1)[1].strip());
        detail = str(body["error"]["message"]);
    } except Exception {
        detail = "";
    }
    if status == 401 and "didn't provide an API key" in detail {
        return "no key: the server was sent no API key (set OPENAI_API_KEY)";
    }
    if status in [401, 403] {
        return "a wrong key: the server refused the key in OPENAI_API_KEY";
    }
    if status == 404 and detail {
        return "a wrong model: " + detail.split(", learn more")[0];
    }
    if status == 429 {
        return "the server refused for now (rate limit or quota)"
            + (f": {detail}" if detail else "");
    }
    return f"the model's server answered {status}" + (f": {detail}" if detail else "");
}

impl checked(r: ReadReceipt) -> ReadReceipt {
    if r.shop.strip() == "" {
        raise ModelUnusable(
            why="a reply that does not fit: the model found no shop name on the receipt"
        );
    }
    try {
        r.date = datetime.date.fromisoformat(r.date.strip()).isoformat();
    } except ValueError {
        raise ModelUnusable(
            why=f"a reply that does not fit: '{r.date}' is not a date written YYYY-MM-DD"
        );
    }
    if not r.lines {
        raise ModelUnusable(
            why="a reply that does not fit: the model found nothing bought on the receipt"
        );
    }
    for l in r.lines {
        if l.thing.strip() == "" or l.qty <= 0 or l.unit_price < 0 or l.total < 0 {
            raise ModelUnusable(
                why="a reply that does not fit: a line has no name, no count or a negative price"
            );
        }
    }
    return r;
}

impl read_photo(photo: Photo) -> ReadReceipt {
    try {
        return checked(read_receipt(File(photo.data, photo.ctype)));
    } except (ByError, CodecError) as e {
        raise ModelUnusable(why=model_problem(e));
    }
}

impl use_answerer(answerer: dyn By) {
    reader = answerer;
}
