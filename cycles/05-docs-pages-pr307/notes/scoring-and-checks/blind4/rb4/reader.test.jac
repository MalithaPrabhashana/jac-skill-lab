import os;
import tempfile;
import from stdjac { By, ByCall, ByError }

glob TINY_PNG: bytes = bytes.fromhex(
    "89504e470d0a1a0a0000000d49484452000000010000000108000000003a7e9b550000000a49444154789c63f80f0001010100b138f6140000000049454e44ae426082",
);

glob TINY_JPEG: bytes = bytes.fromhex("ffd8ffe000104a46494600010100000100010000ffd9");

obj Canned(By) {
    has answer: dict[str, any],
        asked: list[ByCall] = [];

    def invoke(call: ByCall) -> any {
        self.asked.append(call);
        return call.decode(self.answer);
    }
}

obj Failing(By) {
    has message: str;

    def invoke(call: ByCall) -> any {
        raise ByError(self.message);
    }
}

def write_file(name: str, data: bytes) -> str {
    path = os.path.join(tempfile.mkdtemp(), name);
    with open(path, "wb") as f {
        f.write(data);
    }
    return path;
}

def refusal(path: str) -> str {
    try {
        check_photo(path);
    } except PhotoRefused as e {
        return str(e);
    }
    return "";
}

def greenleaf -> dict[str, any] {
    return {
        "shop": "  Greenleaf   Market ",
        "date": "2026-05-03",
        "lines": [
            {
                "thing": "Milk 1L",
                "quantity": 2,
                "unit_price": 1.19,
                "amount": 2.38,
                "category": "DRINK",
            },
            {"thing": "Bread", "quantity": 0, "unit_price": 0, "amount": 2.4, "category": "FOOD"},
            {"thing": " ", "quantity": 1, "unit_price": 1, "amount": 1, "category": "OTHER"},
        ],
    };
}

test "a PNG or a JPEG of 2 MB at most is taken" {
    png = check_photo(write_file("r.png", TINY_PNG));
    assert png.image.ctype == "image/png" and len(png.digest) == 64;
    assert check_photo(write_file("r.jpeg", TINY_JPEG)).image.ctype == "image/jpeg";
    assert check_photo(write_file("named-wrong.gif", TINY_PNG)).image.ctype == "image/png";
}

test "a photo that is not a PNG or JPEG is refused" {
    assert refusal(write_file("r.png", b"GIF89a not a png")).endswith("is not a PNG or JPEG photo");
    assert refusal(write_file("notes.txt", b"milk 1.19")).endswith("is not a PNG or JPEG photo");
    assert refusal(write_file("empty.png", b"")).endswith("is not a PNG or JPEG photo");
}

test "a photo larger than 2 MB is refused" {
    big = write_file("big.png", TINY_PNG + bytes(2 * 1024 * 1024));
    assert refusal(big).endswith("is 2.0 MB, and a photo may be 2 MB at most");
    exactly = write_file("edge.png", TINY_PNG + bytes(2 * 1024 * 1024 - len(TINY_PNG)));
    assert refusal(exactly) == "";
}

test "a missing photo or a folder is refused" {
    assert refusal("/no/such/receipt.png") == "/no/such/receipt.png: there is no such file";
    assert refusal(tempfile.mkdtemp()).endswith("is not a file");
}

test "a receipt is read from the model's answer and tidied" {
    canned = Canned(answer=greenleaf());
    READER = canned;
    read = read_photo(check_photo(write_file("r.png", TINY_PNG)));
    assert read.shop == "Greenleaf Market" and read.date == "2026-05-03";
    assert [(l.thing, l.quantity, l.unit_price, l.amount, l.category) for l in read.lines] == [
        ("Milk 1L", 2.0, 1.19, 2.38, Category.DRINK),
        ("Bread", 1.0, 2.4, 2.4, Category.FOOD),
    ];
    call = canned.asked[0];
    assert call.name == "read_receipt";
    assert list(call.files.keys()) == ["file-1"];
    assert call.files["file-1"].ctype == "image/png";
    assert "category" in str(call.result_schema);
}

test "a date that is not a real date is left empty" {
    answer = greenleaf();
    answer["date"] = "2026-02-30";
    READER = Canned(answer=answer);
    assert read_photo(check_photo(write_file("r.png", TINY_PNG))).date == "";
}

test "a reply that does not fit is a model failure" {
    READER = Canned(answer={"shop": "Greenleaf Market", "lines": "milk"});
    try {
        read_photo(check_photo(write_file("r.png", TINY_PNG)));
        assert False;
    } except ModelUnusable as e {
        assert str(e).startswith("a reply that does not fit");
    }
}

test "each way the model's API fails is named" {
    photo = check_photo(write_file("r.png", TINY_PNG));
    failures = {
        "the model's API answered 401: {\"error\": {\"message\": \"Incorrect API key provided: "
        "sk-x.\"}}": "a wrong key",
        "the model's API can't be reached: <urlopen error [Errno 61] Connection refused>": "no "
            "network",
        "the model's API answered 404: {\"error\": {\"message\": \"The model `x` does not "
        "exist.\"}}": "the model's API refused the request (404: The model `x` does not exist.)",
        "read_receipt: the model's reply doesn't fit its result": "a reply that does not fit",
    };
    os.environ["OPENAI_API_KEY"] = "sk-test";
    for (message, said) in failures.items() {
        READER = Failing(message=message);
        try {
            read_photo(photo);
            assert False;
        } except ModelUnusable as e {
            assert str(e).startswith(said), str(e);
        }
    }
}
