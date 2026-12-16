import os;
import tempfile;
import from stdjac { By, ByCall, ByError }

obj FixedAnswer(By) {
    has answer: any = None,
        failure: str = "",
        asked: int = 0,
        kinds: list[str] = [];

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        for f in call.files.values() {
            self.kinds.append(f.ctype);
        }
        if self.failure != "" {
            raise ByError(self.failure);
        }
        return call.decode(self.answer);
    }
}

glob CORNER: dict[str, any] = {
    "shop": "Corner Store 24",
    "date": "2026-05-11",
    "lines": [
        {"thing": "Milk 1L", "quantity": 1, "price": 1.45, "category": "FOOD"},
        {"thing": "Cola 2L", "quantity": 2, "price": 1.89, "category": "DRINK"},
        {"thing": "Paper towels", "quantity": 1, "price": 4.2, "category": "HOUSEHOLD"},
    ],
};

def photo_file(name: str, data: bytes) -> str {
    path = os.path.join(tempfile.mkdtemp(), name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def png_bytes(size: int) -> bytes {
    return b"\x89PNG\r\n\x1a\n" + b"\x00" * (size - 8);
}

test "a receipt photo is read through the model as a receipt" {
    fixed = FixedAnswer(answer=CORNER);
    reader = fixed;
    photo = check_photo(photo_file("corner.png", png_bytes(4000)));
    read = read_photo(photo);
    assert fixed.asked == 1;
    assert fixed.kinds == ["image/png"];
    assert read.shop == "Corner Store 24";
    assert read.date == "2026-05-11";
    assert [(l.thing, l.quantity, l.price, l.category.name) for l in read.lines] == [
        ("Milk 1L", 1.0, 1.45, "FOOD"),
        ("Cola 2L", 2.0, 1.89, "DRINK"),
        ("Paper towels", 1.0, 4.2, "HOUSEHOLD"),
    ];
}

test "a JPEG photo is sent as a JPEG" {
    fixed = FixedAnswer(answer=CORNER);
    reader = fixed;
    read_photo(check_photo(photo_file("corner.jpg", b"\xff\xd8\xff\xe0" + b"\x00" * 400)));
    assert fixed.kinds == ["image/jpeg"];
}

test "a photo that is not PNG or JPEG is refused before the model is asked" {
    try {
        check_photo(photo_file("notes.png", b"just some text, not a photo"));
        assert False;
    } except PhotoRefused as e {
        assert "not a PNG or JPEG" in str(e);
    }
    try {
        check_photo(photo_file("scan.gif", b"GIF89a" + b"\x00" * 100));
        assert False;
    } except PhotoRefused {}
}

test "a photo larger than 2 MB is refused, and one of 2 MB is not" {
    try {
        check_photo(photo_file("big.png", png_bytes(2 * 1024 * 1024 + 1)));
        assert False;
    } except PhotoRefused as e {
        assert "2 MB at most" in str(e);
    }
    assert check_photo(photo_file("edge.png", png_bytes(2 * 1024 * 1024))).ctype == "image/png";
}

test "a photo that is not there is refused" {
    try {
        check_photo(os.path.join(tempfile.mkdtemp(), "nothing.png"));
        assert False;
    } except PhotoRefused as e {
        assert "no such file" in str(e);
    }
}

test "a reply that does not fit the receipt is a model failure" {
    reader = FixedAnswer(answer={"shop": "X", "date": "2026-05-11", "lines": "none"});
    photo = check_photo(photo_file("a.png", png_bytes(100)));
    try {
        read_photo(photo);
        assert False;
    } except ModelFailed as e {
        assert "doesn't fit" in str(e);
    }
    reader = FixedAnswer(answer={"shop": "X", "date": "last Tuesday", "lines": CORNER["lines"]});
    try {
        read_photo(photo);
        assert False;
    } except ModelFailed as e {
        assert "doesn't fit" in str(e) and "not a date" in str(e);
    }
    reader = FixedAnswer(answer={"shop": "X", "date": "2026-05-11", "lines": []});
    try {
        read_photo(photo);
        assert False;
    } except ModelFailed as e {
        assert "no lines" in str(e);
    }
}

test "each way the model fails is named in one line" {
    photo = check_photo(photo_file("a.png", png_bytes(100)));
    cases = [
        (
            "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>",
            "no network",
        ),
        ("the model's API answered 401: {\n \"error\": \"Incorrect API key\"\n}", "key"),
        (
            "the model's API answered 404: {\"message\": \"The model `gpt-x` does not exist\"}",
            "'gpt-x'",
        ),
        ("read_receipt: the model's reply doesn't fit its result", "doesn't fit"),
    ];
    for (failure, said) in cases {
        reader = FixedAnswer(failure=failure);
        try {
            read_photo(photo);
            assert False;
        } except ModelFailed as e {
            assert said in str(e), str(e);
            assert "\n" not in str(e);
        }
    }
}

test "a wrong key and a missing key are told apart" {
    kept = os.environ.get("OPENAI_API_KEY", "");
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert "wrong key" in explain(ByError("the model's API answered 401: {}"));
    os.environ["OPENAI_API_KEY"] = "";
    assert "no API key" in explain(ByError("the model's API answered 401: {}"));
    os.environ["OPENAI_API_KEY"] = kept;
}

test "without a key or a local server the model is not asked" {
    kept_key = os.environ.get("OPENAI_API_KEY", "");
    kept_address = os.environ.get("JAC_LLM_ADDRESS", "");
    os.environ["OPENAI_API_KEY"] = "";
    os.environ["JAC_LLM_ADDRESS"] = "";
    try {
        model_ready();
        assert False;
    } except ModelFailed as e {
        assert "no API key" in str(e);
    }
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:11434/v1";
    model_ready();
    os.environ["OPENAI_API_KEY"] = kept_key;
    os.environ["JAC_LLM_ADDRESS"] = kept_address;
}
