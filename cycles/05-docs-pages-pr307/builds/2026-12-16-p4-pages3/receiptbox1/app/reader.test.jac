import tempfile;
import from stdjac { ByCall, ByError }

obj Fixed(By) {
    has reply: dict[str, any] = {},
        asked: int = 0,
        files: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        self.files = len(call.files);
        if not self.reply {
            raise ByError("the model's API can't be reached: Connection refused");
        }
        return call.decode(self.reply);
    }
}

def write_file(name: str, data: bytes) -> str {
    path = os.path.join(tempfile.mkdtemp(), name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def refused(path: str) -> str {
    try {
        check_photo(path);
    } except PhotoError as e {
        return e.text;
    }
    return "";
}

test "a PNG and a JPEG are known by their bytes, not their names" {
    png = check_photo(write_file("a.jpg", b"\x89PNG\r\n\x1a\n" + b"x" * 50));
    jpg = check_photo(write_file("b.png", b"\xff\xd8\xff\xe0" + b"x" * 50));
    assert png.ctype == "image/png" and jpg.ctype == "image/jpeg";
    assert len(png.digest) == 64 and png.digest != jpg.digest;
}

test "other files, missing files and photos over 2 MB are refused" {
    assert "not a PNG or JPEG" in refused(write_file("r.png", b"GIF89a" + b"x" * 50));
    assert "not a PNG or JPEG" in refused(write_file("r.txt", b"milk 1.19\n"));
    assert "no such file" in refused("/no/such/photo.png");
    big = write_file("big.png", b"\x89PNG\r\n\x1a\n" + b"x" * (2 * 1024 * 1024));
    assert "larger than the 2 MB" in refused(big);
    just = write_file("ok.png", b"\x89PNG\r\n\x1a\n" + b"x" * (2 * 1024 * 1024 - 8));
    assert check_photo(just).ctype == "image/png";
}

test "the photo goes to the model as a file, and its reply is read as a Reading" {
    fixed = Fixed(
        reply={
            "is_receipt": True,
            "shop": "Greenleaf Market",
            "date": "2026-05-03",
            "total": 3.57,
            "lines": [
                {"thing": "Milk 1L", "qty": 2, "each": 1.19, "total": 2.38, "category": "DRINK"},
                {"thing": "Bread", "qty": 1, "each": 1.19, "total": 1.19, "category": "FOOD"},
            ],
        },
    );
    reader = fixed;
    r = read_photo(check_photo(write_file("g.png", b"\x89PNG\r\n\x1a\n" + b"x" * 50)));
    assert fixed.asked == 1 and fixed.files == 1;
    assert r.shop == "Greenleaf Market" and r.date == "2026-05-03";
    assert [l.thing for l in r.lines] == ["Milk 1L", "Bread"];
    assert r.lines[0].category == Category.DRINK and r.lines[1].qty == 1.0;
}

test "a failing model reaches the caller as ByError" {
    reader = Fixed();
    try {
        read_photo(check_photo(write_file("g.png", b"\x89PNG\r\n\x1a\n")));
        assert False, "no ByError";
    } except ByError as e {
        assert "can't be reached" in str(e);
    }
}
