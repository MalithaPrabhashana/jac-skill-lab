import from stdjac { ByCall, CodecError }

glob PNG_START: bytes = b"\x89PNG\r\n\x1a\n",
     JPEG_START: bytes = b"\xff\xd8\xff\xe0";

obj Fixed(By) {
    has reply: dict[str, any] = {},
        failure: str = "",
        asked: int = 0,
        ctypes: list[str] = [];

    def invoke(call: ByCall) -> any;
}

impl Fixed.invoke(call: ByCall) -> any {
    self.asked += 1;
    for f in call.files.values() {
        self.ctypes.append(f.ctype);
    }
    if self.failure {
        raise ByError(self.failure);
    }
    return call.decode(self.reply);
}

def greenleaf -> dict[str, any];
def photo_file(name: str, data: bytes) -> str;

impl greenleaf -> dict[str, any] {
    return {
        "is_receipt": True,
        "shop": "GREENLEAF MARKET",
        "date": "2026-05-03",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 2,
                "unit_price": 1.19,
                "total": 2.38,
                "category": "DRINK",
            },
            {
                "thing": "Bread",
                "quantity": 1,
                "unit_price": 2.40,
                "total": 2.40,
                "category": "FOOD",
            },
            {
                "thing": "Dish soap",
                "quantity": 1,
                "unit_price": 2.75,
                "total": 2.75,
                "category": "HOUSEHOLD",
            },
        ],
    };
}

impl photo_file(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

test "a PNG and a JPEG are known by their first bytes, whatever their name" {
    png = check_photo(photo_file("receipt.jpg", PNG_START + b"rest"));
    assert png.ctype == "image/png" and png.data.startswith(PNG_START);
    jpeg = check_photo(photo_file("receipt.png", JPEG_START + b"rest"));
    assert jpeg.ctype == "image/jpeg";
}

test "a photo that is not PNG or JPEG, too large or missing is refused" {
    for (name, data, why) in [
        ("note.png", b"hello", "is not a PNG or JPEG"),
        ("anim.gif", b"GIF89a....", "is not a PNG or JPEG"),
        ("big.png", PNG_START + b"\x00" * (2 * 1024 * 1024), "2 MB at most"),
    ] {
        try {
            check_photo(photo_file(name, data));
            assert False, f"{name} was taken";
        } except PhotoError as e {
            assert why in e.message, e.message;
        }
    }
    try {
        check_photo(os.path.join(os.environ["NEOJAC_TEST_DIR"], "nowhere.png"));
        assert False, "a missing photo was taken";
    } except PhotoError as e {
        assert "no such file" in e.message;
    }
}

test "a photo of exactly 2 MB is taken" {
    data = PNG_START + b"\x00" * (2 * 1024 * 1024 - len(PNG_START));
    assert check_photo(photo_file("edge.png", data)).ctype == "image/png";
}

test "the model is sent the photo, and its reply is read as a receipt" {
    model = Fixed(reply=greenleaf());
    reader = model;
    got = read_photo(check_photo(photo_file("greenleaf.png", PNG_START + b"pixels")));
    assert model.asked == 1 and model.ctypes == ["image/png"];
    assert got.shop == "GREENLEAF MARKET" and got.date == "2026-05-03";
    assert [(l.thing, l.quantity, l.unit_price, l.total) for l in got.lines] == [
        ("Milk 1L", 2.0, 1.19, 2.38),
        ("Bread", 1.0, 2.40, 2.40),
        ("Dish soap", 1.0, 2.75, 2.75),
    ];
    assert [l.category for l in got.lines] == [Category.DRINK, Category.FOOD, Category.HOUSEHOLD];
}

test "a line missing its total, price or quantity is filled in, and a blank one dropped" {
    reply = greenleaf();
    reply["lines"] = [
        {"thing": "Cola 2L", "quantity": 2, "unit_price": 1.89, "total": 0, "category": "DRINK"},
        {
            "thing": "Paper towels",
            "quantity": 0,
            "unit_price": 0,
            "total": 4.20,
            "category": "HOUSEHOLD",
        },
        {"thing": "  ", "quantity": 1, "unit_price": 1, "total": 1, "category": "OTHER"},
    ];
    reader = Fixed(reply=reply);
    got = read_photo(check_photo(photo_file("corner.png", PNG_START)));
    assert [(l.thing, l.quantity, l.unit_price, l.total) for l in got.lines] == [
        ("Cola 2L", 2.0, 1.89, 3.78),
        ("Paper towels", 1.0, 4.20, 4.20),
    ];
}

test "a picture that is no receipt, or has no lines, is refused as a wrong file" {
    photo = check_photo(photo_file("cat.png", PNG_START));
    reader = Fixed(reply={"is_receipt": False, "shop": "", "date": "", "lines": []});
    try {
        read_photo(photo);
        assert False, "a picture that is no receipt was read";
    } except PhotoError as e {
        assert "does not look like a shop receipt" in e.message;
    }
    empty = greenleaf();
    empty["lines"] = [];
    reader = Fixed(reply=empty);
    try {
        read_photo(photo);
        assert False, "a receipt with no lines was read";
    } except PhotoError as e {
        assert "no lines" in e.message;
    }
}

test "a date that is not YYYY-MM-DD is a reply that does not fit" {
    reply = greenleaf();
    reply["date"] = "3 May 2026";
    reader = Fixed(reply=reply);
    try {
        read_photo(check_photo(photo_file("greenleaf.png", PNG_START)));
        assert False, "a wrong date was taken";
    } except ByError as e {
        assert "doesn't fit" in str(e);
    }
}

test "a reply of the wrong shape is refused when it is decoded" {
    reply = greenleaf();
    reply["lines"] = [
        {"thing": "Gum", "quantity": 1, "unit_price": 0.5, "total": 0.5, "category": "SNACKS"},
    ];
    reader = Fixed(reply=reply);
    try {
        read_photo(check_photo(photo_file("greenleaf.png", PNG_START)));
        assert False, "a category that is none was taken";
    } except CodecError {}
}

test "a model that fails reaches the caller as ByError" {
    model = Fixed(failure="the model's API can't be reached: Connection refused");
    reader = model;
    try {
        read_photo(check_photo(photo_file("greenleaf.png", PNG_START)));
        assert False, "no ByError";
    } except ByError as e {
        assert "can't be reached" in str(e);
    }
    assert model.asked == 1;
}

test "a model name in the settings replaces the stand-in, and none keeps it" {
    model = Fixed(reply=greenleaf());
    reader = model;
    use_model("");
    assert reader is model;
    use_model("gpt-5.4-mini");
    assert reader is not model;
}
