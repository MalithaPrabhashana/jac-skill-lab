import from stdjac { ByCall }

obj Canned(By) {
    has answer: dict[str, any] = {},
        calls: int = 0,
        shown: list[str] = [];

    def invoke(call: ByCall) -> any {
        self.calls += 1;
        for f in call.files.values() {
            self.shown.append(str(f.ctype));
        }
        return call.decode(self.answer);
    }
}

obj Failing(By) {
    has message: str;

    def invoke(call: ByCall) -> any {
        raise ByError(self.message);
    }
}

glob GREENLEAF: dict[str, any] = {
    "shop": "GREENLEAF MARKET",
    "date": "2026-05-03",
    "total": 13.62,
    "lines": [
        {"thing": "Milk 1L", "qty": 2, "price": 1.19, "amount": 2.38, "category": "FOOD"},
        {"thing": "Bread", "qty": 1, "price": 2.40, "amount": 2.40, "category": "FOOD"},
        {"thing": "Apples 1kg", "qty": 1, "price": 3.10, "amount": 3.10, "category": "FOOD"},
        {"thing": "Dish soap", "qty": 1, "price": 2.75, "amount": 2.75, "category": "HOUSEHOLD"},
        {"thing": "Orange juice", "qty": 1, "price": 2.99, "amount": 2.99, "category": "DRINK"},
    ],
};

def test_file(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def png(name: str, size: int = 200) -> str {
    head = b"\x89PNG\r\n\x1a\n";
    return test_file(name, head + b"\x00" * (size - len(head)));
}

def refused(path: str) -> str {
    try {
        photo_of(path);
    } except BadPhoto as e {
        return str(e);
    }
    return "";
}

test "a PNG and a JPEG pass the checks" {
    p = photo_of(png("a.png"));
    assert p.image.ctype == "image/png";
    assert p.name == "a.png";
    assert len(p.digest) == 64;
    j = photo_of(test_file("b.jpg", b"\xff\xd8\xff\xe0" + b"\x00" * 50));
    assert j.image.ctype == "image/jpeg";
    assert p.digest != j.digest;
}

test "the type is read from the bytes, not the name" {
    assert photo_of(png("really-a-png.jpg")).image.ctype == "image/png";
    assert "not a PNG or JPEG" in refused(test_file("fake.png", b"GIF89a" + b"\x00" * 20));
    assert "not a PNG or JPEG" in refused(test_file("notes.txt", b"milk 1.19\n"));
    assert "not a PNG or JPEG" in refused(test_file("empty.png", b""));
}

test "a photo of more than 2 MB is refused, one of 2 MB is not" {
    assert refused(png("just.png", 2 * 1024 * 1024)) == "";
    message = refused(png("big.png", 2 * 1024 * 1024 + 1));
    assert "2 MB at most" in message, message;
}

test "a missing file and a folder are refused" {
    dir_ = os.environ["NEOJAC_TEST_DIR"];
    assert "no such file" in refused(os.path.join(dir_, "nowhere.png"));
    assert "folder" in refused(dir_);
}

test "a receipt is read through the model, stood in for by a fixed answer" {
    stand_in = Canned(answer=GREENLEAF);
    use_reader(stand_in);
    got = read_receipt(photo_of(png("greenleaf.png")));
    assert stand_in.calls == 1;
    assert stand_in.shown == ["image/png"];
    assert got.shop == "GREENLEAF MARKET";
    assert got.date == "2026-05-03";
    assert [ln.thing for ln in got.lines] == [
        "Milk 1L",
        "Bread",
        "Apples 1kg",
        "Dish soap",
        "Orange juice",
    ];
    assert got.lines[4].category == Category.DRINK;
    bought = bought_of(got);
    assert [(b.qty, b.price, b.amount) for b in bought][0] == (2.0, 119, 238);
    assert sum([b.amount for b in bought]) == cents_of(got.total);
    assert [b.category for b in bought][3] == Category.HOUSEHOLD;
}

test "a line with only its price or only its amount is filled in" {
    use_reader(
        Canned(
            answer={
                "shop": "Corner Store 24",
                "date": "11/05/2026",
                "lines": [
                    {
                        "thing": " Cola   2L ",
                        "qty": 2,
                        "price": 0,
                        "amount": 3.78,
                        "category": "DRINK",
                    },
                    {
                        "thing": "Paper towels",
                        "qty": 0,
                        "price": 4.2,
                        "amount": 0,
                        "category": "HOUSEHOLD",
                    },
                    {"thing": "  ", "qty": 1, "price": 1, "amount": 1, "category": "OTHER"},
                ],
            },
        ),
    );
    got = read_receipt(photo_of(png("corner.png")));
    assert got.total == 0.0;
    bought = bought_of(got);
    assert [(b.thing, b.qty, b.price, b.amount) for b in bought] == [
        ("Cola 2L", 2.0, 189, 378),
        ("Paper towels", 1.0, 420, 420),
    ];
    assert clean_date(got.date) == "";
}

test "a reply that does not fit a receipt is the model failing" {
    use_reader(Canned(answer={"shop": "GREENLEAF MARKET", "lines": "milk"}));
    try {
        read_receipt(photo_of(png("odd.png")));
        assert False, "no error";
    } except ModelUnusable as e {
        assert str(e) == "the model's reply doesn't fit a receipt";
    }
}

test "a model that can't be used says which way, in one line" {
    os.environ["OPENAI_API_KEY"] = "";
    os.environ["JAC_LLM_KEY"] = "";
    cases = [
        (
            "the model's API answered 401: {\n \"error\": \"You didn't provide an API key.\"\n}",
            "no API key: set OPENAI_API_KEY",
        ),
        (
            "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>",
            "the model can't be reached: no network, or the server is down",
        ),
        (
            "read_photo: the model's reply doesn't fit its result",
            "the model's reply doesn't fit a receipt",
        ),
        (
            "the model's API answered 404: {\"message\": \"The model `gpt-0` does not exist\"}",
            "the model gpt-0 isn't available: set another with JAC_LLM_MODEL",
        ),
        (
            "the model's API answered 500: {\nbusy\n}",
            "the model can't be used: the model's API answered 500: {",
        ),
    ];
    for (message, said) in cases {
        use_reader(Failing(message=message));
        try {
            read_receipt(photo_of(png("x.png")));
            assert False, "no error";
        } except ModelUnusable as e {
            assert str(e) == said, str(e);
            assert "\n" not in str(e);
        }
    }
}

test "a refused key is told from a missing one" {
    os.environ["OPENAI_API_KEY"] = "sk-wrong";
    use_reader(Failing(message="the model's API answered 401: {\"code\": \"invalid_api_key\"}"));
    try {
        read_receipt(photo_of(png("y.png")));
        assert False, "no error";
    } except ModelUnusable as e {
        assert str(e) == "the API key was refused: check OPENAI_API_KEY";
    }
}

test "dates are kept only when written YYYY-MM-DD" {
    assert clean_date(" 2026-06-01 ") == "2026-06-01";
    assert clean_date("June 1") == "";
    assert clean_date("") == "";
}
