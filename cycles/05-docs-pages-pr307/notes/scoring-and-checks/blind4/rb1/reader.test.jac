import os;
import from stdjac { ByError, CodecError }

def project_dir -> str {
    return os.environ["NEOJAC_TEST_DIR"].split(os.sep + ".jac" + os.sep)[0];
}

def sample(name: str) -> str {
    return os.path.join(project_dir(), "samples", name);
}

def scratch(name: str, data: bytes) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def refusal(path: str) -> str {
    try {
        load_photo(path);
    } except PhotoError as e {
        return str(e);
    }
    return "";
}

def greenleaf_answer -> dict[str, any] {
    return {
        "is_receipt": True,
        "shop": "GREENLEAF MARKET",
        "date": "2026-05-03",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 2,
                "unit_price": 1.19,
                "amount": 2.38,
                "category": "FOOD",
            },
            {
                "thing": "Bread",
                "quantity": 1,
                "unit_price": 2.40,
                "amount": 2.40,
                "category": "FOOD",
            },
            {
                "thing": "Apples 1kg",
                "quantity": 1,
                "unit_price": 3.10,
                "amount": 3.10,
                "category": "FOOD",
            },
            {
                "thing": "Dish soap",
                "quantity": 1,
                "unit_price": 2.75,
                "amount": 2.75,
                "category": "HOUSEHOLD",
            },
            {
                "thing": "Orange juice",
                "quantity": 1,
                "unit_price": 2.99,
                "amount": 2.99,
                "category": "DRINK",
            },
        ],
    };
}

test "a PNG and a JPEG are taken, by their bytes" {
    png = load_photo(sample("greenleaf-2026-05-03.png"));
    assert png.image.ctype == "image/png" and png.image.size == 21990;
    assert len(png.digest) == 64;
    jpeg = load_photo(scratch("receipt.jpg", b"\xff\xd8\xff\xe0" + b"\x00" * 100));
    assert jpeg.image.ctype == "image/jpeg";
    assert load_photo(scratch("named-wrong.dat", b"\x89PNG\r\n\x1a\n" + b"\x00" * 10)).image.ctype
        == "image/png";
}

test "a photo that is not PNG or JPEG, too large, or missing is refused" {
    assert refusal(scratch("notes.png", b"just some text")).endswith("not a PNG or JPEG photo");
    assert refusal(scratch("scan.gif", b"GIF89a" + b"\x00" * 10)).endswith(
        "not a PNG or JPEG photo"
    );
    big = scratch("big.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024));
    assert "a photo may be 2 MB at most" in refusal(big);
    exactly = scratch("limit.png", b"\x89PNG\r\n\x1a\n" + b"\x00" * (2 * 1024 * 1024 - 8));
    assert refusal(exactly) == "";
    assert refusal("/no/such/receipt.png") == "/no/such/receipt.png: no such file";
    assert refusal(os.environ["NEOJAC_TEST_DIR"]).endswith("not a file");
}

test "reading a receipt sends the photo and keeps what the model answered" {
    s = StandIn(answers=[greenleaf_answer()]);
    use_stand_in(s);
    photo = load_photo(sample("greenleaf-2026-05-03.png"));
    draft = read_receipt(photo.image);
    assert len(s.asked) == 1;
    call = s.asked[0];
    assert call.name == "read_receipt";
    assert "shop receipt" in call.doc;
    assert list(call.files.keys()) == ["file-1"];
    sent: File = call.files["file-1"];
    assert sent.ctype == "image/png" and sent.read() == photo.image.read();
    assert "lines" in str(call.result_schema);
    assert draft.is_receipt and draft.shop == "GREENLEAF MARKET" and draft.date == "2026-05-03";
    assert [d.thing for d in draft.lines] == [
        "Milk 1L",
        "Bread",
        "Apples 1kg",
        "Dish soap",
        "Orange juice",
    ];
    assert [d.category for d in draft.lines] == [
        Category.FOOD,
        Category.FOOD,
        Category.FOOD,
        Category.HOUSEHOLD,
        Category.DRINK,
    ];
    assert draft.lines[0].quantity == 2.0 and draft.lines[0].unit_price == 1.19;
}

test "an answer that does not fit a receipt is refused" {
    use_stand_in(StandIn(answers=[{"shop": "X", "lines": "none"}]));
    try {
        read_receipt(load_photo(sample("cornerstore-2026-05-11.png")).image);
        assert False, "no error";
    } except CodecError as e {
        assert trouble(e).startswith("a reply that does not fit");
    }
}

test "a model that can't be reached is a ByError" {
    use_stand_in(
        StandIn(
            failure="the model's API can't be reached: <urlopen error [Errno 61] Connection "
                "refused>",
        ),
    );
    try {
        read_receipt(load_photo(sample("cornerstore-2026-05-11.png")).image);
        assert False, "no error";
    } except ByError as e {
        assert trouble(e).startswith("no network:");
    }
}
