import from stdjac { ByCall }

obj Fixed(By) {
    has answer: dict[str, any] = {},
        asked: list[dict[str, any]] = [];

    def invoke(call: ByCall) -> any {
        self.asked.append({"name": call.name, "args": call.args, "files": len(call.files)});
        return call.decode(self.answer);
    }
}

obj Failing(By) {
    has reason: str = "";

    def invoke(call: ByCall) -> any {
        raise ByError(self.reason);
    }
}

glob PNG: bytes = b"\x89PNG\r\n\x1a\n" + b"\x00" * 64,
     JPEG: bytes = b"\xff\xd8\xff\xe0" + b"\x00" * 64,
     CORNER: dict[str, any] = {
         "shop": "Corner Store 24",
         "date": "2026-05-11",
         "lines": [
             {"thing": "Milk 1L", "qty": 1, "unit_price": 1.45, "amount": 1.45, "category": "FOOD"},
             {
                 "thing": "Cola 2L",
                 "qty": 2,
                 "unit_price": 1.89,
                 "amount": 3.78,
                 "category": "DRINK",
             },
             {
                 "thing": "Paper towels",
                 "qty": 1,
                 "unit_price": 4.2,
                 "amount": 4.2,
                 "category": "HOUSEHOLD",
             },
         ],
     };

def written(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

test "PNG and JPEG photos are taken, by their bytes" {
    assert photo_file(written("a.png", PNG)).ctype == "image/png";
    assert photo_file(written("b.jpg", JPEG)).ctype == "image/jpeg";
    assert photo_file(written("c.data", PNG)).ctype == "image/png";
}

test "a photo that is no PNG or JPEG, too large or missing is refused" {
    for (name, data, says) in [
        ("note.png", b"hello, I am text", "not a PNG or JPEG"),
        ("gif.png", b"GIF89a" + b"\x00" * 16, "not a PNG or JPEG"),
        ("big.png", PNG + b"\x00" * (2 * 1024 * 1024), "too large"),
    ] {
        try {
            photo_file(written(name, data));
            assert False, f"{name} was taken";
        } except PhotoProblem as e {
            assert says in str(e), str(e);
        }
    }
    try {
        photo_file("/no/such/photo.png");
        assert False, "a missing file was taken";
    } except PhotoProblem as e {
        assert "no such file" in str(e);
    }
}

test "a photo of exactly 2 MB is taken" {
    assert photo_file(written("edge.png", PNG + b"\x00" * (2 * 1024 * 1024 - len(PNG)))).size
        == 2 * 1024 * 1024;
}

test "a receipt is read from the model's answer" {
    model = Fixed(answer=CORNER);
    READER = model;
    read = read_photo(File(PNG, "image/png"));
    assert read.shop == "Corner Store 24" and read.date == "2026-05-11";
    assert [b.thing for b in read.lines] == ["Milk 1L", "Cola 2L", "Paper towels"];
    assert read.lines[1].qty == 2.0 and read.lines[1].category == Category.DRINK;
    assert model.asked[0]["name"] == "read_receipt" and model.asked[0]["files"] == 1;
}

test "a reply that does not fit is the model's problem" {
    READER = Fixed(answer={"shop": "X", "date": "2026-05-11", "lines": "none"});
    try {
        read_photo(File(PNG, "image/png"));
        assert False, "no error";
    } except ModelProblem as e {
        assert "did not fit" in str(e), str(e);
    }
}

test "each way the model fails is said in one line" {
    for (reason, says) in [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"You didn't provide an API "
            "key.\"}}",
            "no key",
        ),
        ("ANTHROPIC_API_KEY isn't set", "no key"),
        ("the model's API answered 401: {\"error\": {\"code\": \"invalid_api_key\"}}", "wrong key"),
        (
            "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>",
            "no network",
        ),
        ("read_receipt: the model's reply doesn't fit its result", "did not fit"),
        (
            "the model's API answered 404: {\"error\": {\"message\": \"The model `x` does not "
            "exist\"}}",
            "JAC_LLM_MODEL",
        ),
        ("the model's API answered 500: {\n  \"error\": \"boom\"\n}", "its API failed"),
    ] {
        READER = Failing(reason=reason);
        try {
            read_photo(File(JPEG, "image/jpeg"));
            assert False, "no error";
        } except ModelProblem as e {
            assert says in str(e), f"{reason!r} gave {e}";
            assert "\n" not in str(e), f"{e!r} is more than one line";
        }
    }
}
