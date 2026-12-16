import from stdjac { ByCall }

glob PNG_START: bytes = b"\x89PNG\r\n\x1a\n";

glob GREENLEAF: dict[str, any] = {
    "is_receipt": True,
    "shop": "Greenleaf Market",
    "date": "2026-05-03",
    "lines": [
        {
            "thing": "Milk 1L",
            "category": "FOOD",
            "quantity": 2,
            "unit_price": 1.19,
            "line_total": 2.38,
        },
        {
            "thing": "Dish soap",
            "category": "HOUSEHOLD",
            "quantity": 1,
            "unit_price": 2.75,
            "line_total": 2.75,
        },
        {
            "thing": "Orange juice",
            "category": "DRINK",
            "quantity": 1,
            "unit_price": 2.99,
            "line_total": 2.99,
        },
    ],
};

obj Fixed(By) {
    has reply: dict[str, any] = {},
        failure: str = "",
        asked: int = 0,
        kinds: list[str] = [];

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        for f in call.files.values() {
            self.kinds.append(f.ctype);
        }
        if self.failure {
            raise ByError(self.failure);
        }
        return call.decode(self.reply);
    }
}

def scratch(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def png(name: str) -> Photo {
    return check_photo(scratch(name, PNG_START + b"a receipt"));
}

def refused(path: str) -> str {
    try {
        check_photo(path);
    } except Refused as e {
        return str(e);
    }
    return "";
}

def trouble(failure: str) -> str {
    reader = Fixed(failure=failure);
    try {
        read_receipt(png("r.png"));
    } except ModelTrouble as e {
        return str(e);
    }
    return "";
}

test "a PNG or a JPEG of 2 MB at most is taken, by its bytes" {
    p = png("receipt.png");
    assert p.ctype == "image/png" and len(p.digest) == 64;
    j = check_photo(scratch("receipt.jpg", b"\xff\xd8\xff\xe0 jpeg"));
    assert j.ctype == "image/jpeg";
    named_wrong = check_photo(scratch("receipt.dat", PNG_START));
    assert named_wrong.ctype == "image/png";
    assert check_photo(scratch("edge.png", PNG_START + b"x" * (MOST_BYTES - 8))).ctype
        == "image/png";
}

test "anything else is refused before the model is asked" {
    reader = Fixed(reply=GREENLEAF);
    assert "not a PNG or JPEG" in refused(scratch("notes.txt", b"hello"));
    assert "not a PNG or JPEG" in refused(scratch("fake.png", b"GIF89a"));
    assert "too large" in refused(scratch("big.png", PNG_START + b"x" * MOST_BYTES));
    assert "no such file" in refused(os.path.join(os.environ["NEOJAC_TEST_DIR"], "absent.png"));
    assert "is a folder" in refused(os.environ["NEOJAC_TEST_DIR"]);
}

test "the model's reply becomes the shop, the date and the lines" {
    fixed = Fixed(reply=GREENLEAF);
    reader = fixed;
    got = read_receipt(png("greenleaf.png"));
    assert fixed.asked == 1 and fixed.kinds == ["image/png"];
    assert (got.shop, got.date) == ("Greenleaf Market", "2026-05-03");
    bought = to_bought(got);
    assert [(b.thing, b.category, b.qty, b.price, b.amount) for b in bought] == [
        ("Milk 1L", Category.FOOD, 2.0, 119, 238),
        ("Dish soap", Category.HOUSEHOLD, 1.0, 275, 275),
        ("Orange juice", Category.DRINK, 1.0, 299, 299),
    ];
}

test "a date that is not YYYY-MM-DD is kept as none, and a missing price is worked out" {
    reader = Fixed(
        reply={
            "is_receipt": True,
            "shop": "Kiosk",
            "date": "3 May",
            "lines": [
                {
                    "thing": "Tea",
                    "category": "DRINK",
                    "quantity": 4,
                    "unit_price": 0,
                    "line_total": 6.0,
                },
                {
                    "thing": "Buns",
                    "category": "FOOD",
                    "quantity": 0,
                    "unit_price": 0.5,
                    "line_total": 0,
                },
                {
                    "thing": " ",
                    "category": "OTHER",
                    "quantity": 1,
                    "unit_price": 1,
                    "line_total": 1,
                },
            ],
        },
    );
    got = read_receipt(png("kiosk.png"));
    assert got.date == "";
    assert [(b.thing, b.qty, b.price, b.amount) for b in to_bought(got)] == [
        ("Tea", 4.0, 150, 600),
        ("Buns", 1.0, 50, 50),
    ];
}

test "a photo that is no receipt is refused" {
    reader = Fixed(reply={"is_receipt": False, "shop": "", "date": "", "lines": []});
    try {
        read_receipt(png("cat.png"));
        assert False, "not refused";
    } except Refused as e {
        assert "no shop receipt" in str(e);
    }
}

test "each way the model fails is one line that says which" {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    assert trouble("the model's API can't be reached: Connection refused").startswith(
        "the model can't be reached"
    );
    assert trouble("the model's API answered 401: {\n \"error\": \"bad key\"\n}").startswith(
        "the API key was refused"
    );
    assert trouble("read_photo: the model's reply doesn't fit its result (.shop): {}").startswith(
        "the model's reply did not fit"
    );
    assert trouble("read_photo: the model declined this request").startswith(
        "the model's reply did not fit"
    );
    assert "\n" not in trouble("the model's API answered 500: oops\nmore");
}

test "a reply that does not decode is a reply that does not fit" {
    reader = Fixed(reply={"shop": 7});
    try {
        read_receipt(png("r.png"));
        assert False, "no ModelTrouble";
    } except ModelTrouble as e {
        assert str(e).startswith("the model's reply did not fit");
    }
}
