import from stdjac { ByCall }

glob GREENLEAF: dict[str, any] = {
    "shop": "Greenleaf Market",
    "date": "2026-06-01",
    "lines": [
        {"thing": "milk", "qty": 3, "price": 3.27, "category": "DRINK"},
        {"thing": "coffee beans", "qty": 1, "price": 8.5, "category": "DRINK"},
        {"thing": "bananas", "qty": 6, "price": 1.5, "category": "FOOD"},
        {"thing": "laundry liquid", "qty": 1, "price": 6.99, "category": "HOUSEHOLD"},
    ],
};

obj Fixed(By) {
    has reply: dict[str, any] = {},
        failure: str = "",
        asked: int = 0,
        files: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        self.files += len(call.files);
        if self.failure {
            raise ByError(self.failure);
        }
        return call.decode(self.reply);
    }
}

def photo(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def png(name: str) -> str {
    return photo(name, b"\x89PNG\r\n\x1a\n" + b"\x00" * 64);
}

def refused(path: str) -> str {
    try {
        read_photo(path);
    } except PhotoRefused as e {
        return str(e);
    }
    return "";
}

def unusable(path: str) -> str {
    try {
        read_photo(path);
    } except ModelUnusable as e {
        return str(e);
    }
    return "";
}

with entry {
    os.environ["OPENAI_API_KEY"] = "sk-test";
    os.environ.pop("JAC_LLM_KEY", None);
    os.environ.pop("JAC_LLM_ADDRESS", None);
}

test "a photo is sent to the model as a file and read into a Reading" {
    fixed = Fixed(reply=GREENLEAF);
    receipt_reader = fixed;
    got = read_photo(png("greenleaf.png"));
    assert fixed.asked == 1 and fixed.files == 1;
    assert got.shop == "Greenleaf Market" and got.date == "2026-06-01";
    assert [l.thing for l in got.lines] == ["milk", "coffee beans", "bananas", "laundry liquid"];
    assert [l.category for l in got.lines] == [
        Category.DRINK,
        Category.DRINK,
        Category.FOOD,
        Category.HOUSEHOLD,
    ];
    assert got.lines[2].qty == 6.0 and got.lines[0].price == 3.27;
}

test "a JPEG is taken too" {
    receipt_reader = Fixed(reply=GREENLEAF);
    f = take_photo(photo("r.jpg", b"\xff\xd8\xff\xe0" + b"\x00" * 64));
    assert f.ctype == "image/jpeg";
    assert read_photo(photo("r2.jpeg", b"\xff\xd8\xff\xe1" + b"\x00" * 64)).shop
        == "Greenleaf Market";
}

test "a file that is not PNG or JPEG is refused before the model is asked" {
    fixed = Fixed(reply=GREENLEAF);
    receipt_reader = fixed;
    assert "is not a PNG or JPEG photo" in refused(photo("notes.png", b"just some text"));
    assert "is not a PNG or JPEG photo" in refused(photo("r.gif", b"GIF89a" + b"\x00" * 64));
    assert fixed.asked == 0;
}

test "a photo over 2 MB is refused before the model is asked" {
    fixed = Fixed(reply=GREENLEAF);
    receipt_reader = fixed;
    big = photo("big.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024));
    assert "at most 2 MB" in refused(big);
    just = photo("just.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024 - 8));
    assert read_photo(just).shop == "Greenleaf Market";
    assert fixed.asked == 1;
}

test "a missing photo is refused" {
    assert "no such file" in refused("/no/such/receipt.png");
}

test "no key is said before anything is sent" {
    fixed = Fixed(reply=GREENLEAF);
    receipt_reader = fixed;
    del os.environ["OPENAI_API_KEY"];
    assert unusable(png("a.png")) == "no API key: set OPENAI_API_KEY";
    assert fixed.asked == 0;
}

test "a wrong key, no network and an unknown model are each said in one line" {
    receipt_reader = Fixed(
        failure="the model's API answered 401: {\n"
            "  \"error\": {\"message\": \"Incorrect API key\"}\n"
            "}",
    );
    assert unusable(png("a.png")) == "a wrong API key: the model's API refused OPENAI_API_KEY";
    receipt_reader = Fixed(failure="the model's API can't be reached: Connection refused");
    assert unusable(png("a.png")) == "no network: the model's API can't be reached";
    receipt_reader = Fixed(failure="the model's API answered 404: {\"error\": \"no model\"}");
    assert "no such model" in unusable(png("a.png"));
    receipt_reader = Fixed(failure="the model's API answered 500: oops");
    assert "\n" not in unusable(png("a.png"));
}

test "a reply that does not fit is said as such" {
    receipt_reader = Fixed(reply={"shop": 7, "date": "2026-06-01"});
    assert unusable(png("a.png")) == "the model's reply did not fit a receipt";
    receipt_reader = Fixed(
        failure="read_receipt: the model's reply doesn't fit its result (x): {}"
    );
    assert unusable(png("a.png")) == "the model's reply did not fit a receipt";
    receipt_reader = Fixed(
        reply={"shop": "Corner", "date": "last Tuesday", "lines": GREENLEAF["lines"]}
    );
    assert "is not a date" in unusable(png("a.png"));
}

test "a photo with no shop or no lines is not taken as a receipt" {
    receipt_reader = Fixed(reply={"shop": "", "date": "2026-06-01", "lines": []});
    assert "does not look like a shop receipt" in refused(png("cat.png"));
}
