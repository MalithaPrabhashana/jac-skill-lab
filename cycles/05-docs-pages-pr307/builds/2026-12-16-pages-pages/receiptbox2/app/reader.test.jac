import os;
import tempfile;
import from stdjac { By, ByCall, ByError }

obj FixedReader(By) {
    has reply: dict[str, any] = {},
        failure: str = "",
        seen: list[str] = [];

    def invoke(call: ByCall) -> any {
        photo: File = call.files["file-1"];
        self.seen.append(f"{call.name} {photo.ctype} {photo.size}");
        if self.failure != "" {
            raise ByError(self.failure);
        }
        return call.decode(self.reply);
    }
}

glob GREENLEAF: dict[str, any] = {
    "seen": "A printed shop receipt.",
    "is_receipt": True,
    "shop": "GREENLEAF MARKET",
    "date": "2026-05-03",
    "lines": [
        {"thing": "Milk 1L", "quantity": 2, "price": 1.19, "category": "FOOD"},
        {"thing": "Dish soap", "quantity": 1, "price": 2.75, "category": "HOUSEHOLD"},
        {"thing": "Orange juice", "quantity": 1, "price": 2.99, "category": "DRINK"},
    ],
};

def photo_file(name: str, data: bytes) -> str {
    path = os.path.join(tempfile.mkdtemp(), name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def png(size: int = 200) -> bytes {
    return b"\x89PNG\r\n\x1a\n" + b"\x00" * size;
}

def jpeg(size: int = 200) -> bytes {
    return b"\xff\xd8\xff\xe0" + b"\x00" * size;
}

test "a PNG and a JPEG are taken, by what their bytes are" {
    p = check_photo(photo_file("r.png", png()));
    assert p.ctype == "image/png" and len(p.data) == 208 and len(p.digest) == 64;
    j = check_photo(photo_file("r.dat", jpeg()));
    assert j.ctype == "image/jpeg";
}

test "a photo that is not PNG or JPEG is refused" {
    for (name, data) in [
        ("r.txt", b"milk 1.19"),
        ("r.png", b"GIF89a" + b"\x00" * 50),
        ("r.jpg", b""),
    ] {
        try {
            check_photo(photo_file(name, data));
            assert False;
        } except PhotoError as e {
            assert "not a PNG or JPEG" in str(e);
        }
    }
}

test "a photo larger than 2 MB is refused, one of 2 MB is taken" {
    assert check_photo(photo_file("ok.png", png(MOST_BYTES - 8))).ctype == "image/png";
    try {
        check_photo(photo_file("big.png", png(MOST_BYTES)));
        assert False;
    } except PhotoError as e {
        assert "larger than the 2 MB" in str(e);
    }
}

test "a missing photo is refused" {
    try {
        check_photo("/no/such/receipt.png");
        assert False;
    } except PhotoError as e {
        assert "no such file" in str(e);
    }
}

test "reading a receipt gives its shop, date, lines and categories" {
    reader = FixedReader(reply=GREENLEAF);
    read_with(reader);
    r = scan(check_photo(photo_file("greenleaf.png", png())));
    read_with(None);
    assert reader.seen == ["read_receipt image/png 208"];
    assert r.shop == "GREENLEAF MARKET" and r.date == "2026-05-03" and r.photo == "greenleaf.png";
    assert [(l.thing, l.quantity, l.price, l.category) for l in r.lines] == [
        ("Milk 1L", 2.0, 1.19, Category.FOOD),
        ("Dish soap", 1.0, 2.75, Category.HOUSEHOLD),
        ("Orange juice", 1.0, 2.99, Category.DRINK),
    ];
    assert len(r.digest) == 64;
}

test "a photo the model finds no receipt in is a wrong file" {
    read_with(
        FixedReader(
            reply={"seen": "A cat.", "is_receipt": False, "shop": "", "date": "", "lines": []}
        ),
    );
    try {
        scan(check_photo(photo_file("cat.jpg", jpeg())));
        assert False;
    } except PhotoError as e {
        assert "no receipt could be read" in str(e);
    } finally {
        read_with(None);
    }
}

test "a reading without a proper date does not fit" {
    reply = dict(GREENLEAF);
    reply["date"] = "3rd of May";
    read_with(FixedReader(reply=reply));
    try {
        scan(check_photo(photo_file("r.png", png())));
        assert False;
    } except ModelError as e {
        assert e.kind == "a reply that does not fit";
    } finally {
        read_with(None);
    }
}

test "a model that fails is named" {
    cases = [
        (
            "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key\"}}",
            "wrong key",
        ),
        ("the model's API can't be reached: Connection refused", "no network"),
        (
            "read_receipt: the model's reply doesn't fit its result (.date): {}",
            "a reply that does not fit",
        ),
    ];
    for (failure, kind) in cases {
        read_with(FixedReader(failure=failure));
        try {
            scan(check_photo(photo_file("r.png", png())));
            assert False;
        } except ModelError as e {
            assert e.kind == kind, f"{failure} gave {e.kind}";
        } finally {
            read_with(None);
        }
    }
}
