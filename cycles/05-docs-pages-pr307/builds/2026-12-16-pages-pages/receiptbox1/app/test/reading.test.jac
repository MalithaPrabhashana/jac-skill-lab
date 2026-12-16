import from stdjac { ByCall }

glob PNG_HEAD: bytes = b"\x89PNG\r\n\x1a\n";

glob JPEG_HEAD: bytes = b"\xff\xd8\xff\xe0";

obj Canned(By) {
    has answer: any,
        asked: list[str] = [];

    def invoke(call: ByCall) -> any {
        for (name, f) in call.files.items() {
            self.asked.append(f"{call.name} {name} {f.ctype} {f.size}");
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

def photo(name: str, head: bytes, size: int = 100) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(head + b"\x00" * (size - len(head)));
    }
    return path;
}

def greenleaf_answer -> dict[str, any] {
    return {
        "is_receipt": True,
        "receipt": {
            "shop": "Greenleaf Market",
            "date": "2026-05-03",
            "lines": [
                {
                    "thing": "Milk 1L",
                    "quantity": 2,
                    "unit_price": 1.19,
                    "price": 2.38,
                    "category": "FOOD",
                },
                {
                    "thing": "Orange juice",
                    "quantity": 1,
                    "unit_price": 2.99,
                    "price": 2.99,
                    "category": "DRINK",
                },
            ],
        },
    };
}

test "a photo's kind is told by its first bytes" {
    assert photo_kind(PNG_HEAD) == "image/png";
    assert photo_kind(JPEG_HEAD) == "image/jpeg";
    assert photo_kind(b"GIF89a") == "";
    assert photo_kind(b"") == "";
}

test "a PNG or JPEG of 2 MB at most opens as a File of its kind" {
    png = open_photo(photo("r.png", PNG_HEAD));
    assert png.ctype == "image/png" and png.size == 100;
    jpeg = open_photo(photo("r.jpg", JPEG_HEAD, MOST_BYTES));
    assert jpeg.ctype == "image/jpeg" and jpeg.size == MOST_BYTES;
}

test "a photo that is no PNG or JPEG is refused, whatever its name says" {
    for (name, head) in [("r.gif", b"GIF89a"), ("fake.png", b"not a png"), ("notes.txt", b"milk")] {
        try {
            open_photo(photo(name, head));
            assert False, name;
        } except BadPhoto as e {
            assert "is not a PNG or JPEG photo" in str(e);
        }
    }
}

test "a photo larger than 2 MB is refused" {
    try {
        open_photo(photo("big.png", PNG_HEAD, MOST_BYTES + 1));
        assert False, "opened";
    } except BadPhoto as e {
        assert "larger than the 2 MB" in str(e);
    }
}

test "a photo that is not there, or is a folder, is refused" {
    try {
        open_photo(os.path.join(os.environ["NEOJAC_TEST_DIR"], "nothere.png"));
        assert False, "opened";
    } except BadPhoto as e {
        assert "no such file" in str(e);
    }
    try {
        open_photo(os.environ["NEOJAC_TEST_DIR"]);
        assert False, "opened";
    } except BadPhoto as e {
        assert "is not a file" in str(e);
    }
}

test "reading a receipt gives the model the photo and keeps what it answers" {
    model = Canned(answer=greenleaf_answer());
    use_reader(model);
    got = read_receipt(open_photo(photo("g.png", PNG_HEAD)), "g.png");
    assert model.asked == ["read_photo file-1 image/png 100"];
    assert got.shop == "Greenleaf Market" and got.date == "2026-05-03";
    assert [(l.thing, l.quantity, l.unit_price, l.price, l.category) for l in got.lines] == [
        ("Milk 1L", 2.0, 1.19, 2.38, Category.FOOD),
        ("Orange juice", 1.0, 2.99, 2.99, Category.DRINK),
    ];
}

test "a photo the model sees no receipt in is a BadPhoto" {
    use_reader(
        Canned(answer={"is_receipt": False, "receipt": {"shop": "", "date": "", "lines": []}})
    );
    try {
        read_receipt(open_photo(photo("cat.png", PNG_HEAD)), "cat.png");
        assert False, "read";
    } except BadPhoto as e {
        assert "cat.png: the model sees no shop receipt in it" == str(e);
    }
}

test "a reply that does not fit is ModelTrouble" {
    use_reader(Canned(answer={"is_receipt": True, "receipt": {"shop": "Greenleaf Market"}}));
    try {
        read_receipt(open_photo(photo("g.png", PNG_HEAD)), "g.png");
        assert False, "read";
    } except ModelTrouble as e {
        assert str(e) == "the model's reply does not fit what was asked";
    }
}

test "a model that cannot be used is ModelTrouble, said in one line" {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    for (message, said) in [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key\"}}",
            "wrong API key",
        ),
        (
            "the model's API can't be reached: <urlopen error [Errno 8] nodename nor servname "
            "provided>",
            "no network",
        ),
        (
            "read_photo: the model's reply doesn't fit its result (x): {}",
            "the model's reply does not fit",
        ),
    ] {
        use_reader(Failing(message=message));
        try {
            read_receipt(open_photo(photo("g.png", PNG_HEAD)), "g.png");
            assert False, message;
        } except ModelTrouble as e {
            assert str(e).startswith(said), str(e);
        }
    }
}
