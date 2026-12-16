import from stdjac { By, ByCall }

glob shown: list[str] = [];

obj Fixed(By) {
    has answer: any = None,
        fails: str = "";

    def invoke(call: ByCall) -> any {
        for (name, f) in call.files.items() {
            shown.append(f"{name} {f.ctype} {f.size}");
        }
        if self.fails != "" {
            raise ByError(self.fails);
        }
        return call.decode(self.answer);
    }
}

def sample(name: str) -> str {
    at = os.path.abspath(os.getcwd());
    while True {
        path = os.path.join(at, "samples", name);
        if os.path.exists(path) {
            return path;
        }
        up = os.path.dirname(at);
        if up == at {
            raise FileNotFoundError(name);
        }
        at = up;
    }
}

def scratch(name: str, data: bytes) -> str {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def corner_answer -> dict[str, any] {
    return {
        "shop": "Corner Store 24",
        "date": "2026-05-11",
        "lines": [
            {"thing": "Milk 1L", "qty": 1, "unit_price": 1.45, "total": 1.45, "category": "FOOD"},
            {"thing": "Cola 2L", "qty": 2, "unit_price": 1.89, "total": 3.78, "category": "DRINK"},
            {
                "thing": "Paper towels",
                "qty": 1,
                "unit_price": 4.20,
                "total": 4.20,
                "category": "HOUSEHOLD",
            },
        ],
    };
}

test "a PNG and a JPEG are known by their bytes" {
    assert photo_kind(b"\x89PNG\r\n\x1a\nrest") == "image/png";
    assert photo_kind(b"\xff\xd8\xff\xe0rest") == "image/jpeg";
    assert photo_kind(b"GIF89a") == "";
    assert photo_kind(b"") == "";
}

test "a sample photo passes the checks" {
    p = check_photo(sample("cornerstore-2026-05-11.png"));
    assert p.ctype == "image/png";
    assert len(p.data) == os.path.getsize(p.path);
    assert len(p.digest) == 64;
}

test "a JPEG passes the checks whatever its name" {
    p = check_photo(scratch("receipt.dat", b"\xff\xd8\xff\xe0" + b"\x00" * 100));
    assert p.ctype == "image/jpeg";
}

test "a file that is not PNG or JPEG is refused" {
    try {
        check_photo(scratch("notes.png", b"just some text"));
        assert False, "text was taken for a photo";
    } except BadPhoto as e {
        assert "not a PNG or JPEG" in str(e);
    }
}

test "a photo larger than 2 MB is refused" {
    path = scratch("big.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024));
    try {
        check_photo(path);
        assert False, "a big photo was taken";
    } except BadPhoto as e {
        assert "larger than the 2 MB" in str(e);
    }
    exact = scratch("exact.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024 - 8));
    assert check_photo(exact).ctype == "image/png";
}

test "a missing file and a folder are refused" {
    try {
        check_photo("/no/such/receipt.png");
        assert False, "a missing file was taken";
    } except BadPhoto as e {
        assert "no such file" in str(e);
    }
    try {
        check_photo(os.environ.get("NEOJAC_TEST_DIR", "."));
        assert False, "a folder was taken";
    } except BadPhoto as e {
        assert "not a file" in str(e);
    }
}

test "reading a receipt gives the model the photo and keeps its answer" {
    reader = Fixed(answer=corner_answer());
    p = check_photo(sample("cornerstore-2026-05-11.png"));
    r = read_photo(p);
    assert shown == [f"file-1 image/png {len(p.data)}"];
    assert r.shop == "Corner Store 24" and r.date == "2026-05-11";
    assert [l.thing for l in r.lines] == ["Milk 1L", "Cola 2L", "Paper towels"];
    assert [l.category for l in r.lines] == [Category.FOOD, Category.DRINK, Category.HOUSEHOLD];
    assert r.lines[1].qty == 2 and r.lines[1].unit_price == 1.89 and r.lines[1].total == 3.78;
}

test "an answer that does not fit the receipt type is a reply that does not fit" {
    reader = Fixed(answer={"shop": 3, "lines": "none"});
    try {
        read_photo(check_photo(sample("cornerstore-2026-05-11.png")));
        assert False, "a wrong answer was taken";
    } except ModelUnusable as e {
        assert e.why.startswith("a reply that does not fit");
    }
}

test "an answer with no date, no lines or an unknown category does not fit" {
    p = check_photo(sample("cornerstore-2026-05-11.png"));
    bad_date = corner_answer();
    bad_date["date"] = "11 May";
    no_lines = corner_answer();
    no_lines["lines"] = [];
    odd = corner_answer();
    odd["lines"][0]["category"] = "TOYS";
    for answer in [bad_date, no_lines, odd] {
        reader = Fixed(answer=answer);
        try {
            read_photo(p);
            assert False, f"took {answer}";
        } except ModelUnusable as e {
            assert e.why.startswith("a reply that does not fit"), e.why;
        }
    }
}

test "a failing model is named by its cause" {
    p = check_photo(sample("cornerstore-2026-05-11.png"));
    cases = [
        (
            "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>",
            "no network",
        ),
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key provided: "
            "sk-x.\"}}",
            "a wrong key",
        ),
        (
            "the model's API answered 401: {\"error\": {\"message\": \"You didn't provide an API "
            "key.\"}}",
            "no key",
        ),
        ("OPENAI_API_KEY isn't set", "no key"),
        ("read_receipt: the model's reply doesn't fit its result", "a reply that does not fit"),
        (
            "the model's API answered 404: {\"error\": {\"message\": \"The model `x` does not "
            "exist.\"}}",
            "a wrong model",
        ),
    ];
    for (message, cause) in cases {
        reader = Fixed(fails=message);
        try {
            read_photo(p);
            assert False, f"{message} was not raised";
        } except ModelUnusable as e {
            assert e.why.startswith(cause), f"{message} -> {e.why}";
            assert "\n" not in e.why;
        }
    }
}

test "no key is found before the model is asked" {
    os.environ.pop("JAC_LLM_ADDRESS", None);
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ.pop("OPENAI_API_KEY", None);
    assert key_problem().startswith("no key");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert key_problem() == "";
    os.environ.pop("OPENAI_API_KEY", None);
    os.environ["JAC_LLM_ADDRESS"] = "http://localhost:11434/v1";
    assert key_problem() == "";
}
