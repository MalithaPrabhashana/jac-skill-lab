import io;
import json;
import os;
import sys;
import tempfile;
import from stdjac { By, ByCall }

obj Receipts(By) {
    has answers: list[dict[str, any]] = [],
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        return call.decode(self.answers[self.asked - 1]);
    }
}

glob GREENLEAF: dict[str, any] = {
    "shop": "Greenleaf Market",
    "date": "2026-05-03",
    "lines": [
        {"thing": "Milk 1L", "quantity": 2, "price": 1.19, "category": "FOOD"},
        {"thing": "Dish soap", "quantity": 1, "price": 2.75, "category": "HOUSEHOLD"},
        {"thing": "Orange juice", "quantity": 1, "price": 2.99, "category": "DRINK"},
    ],
};

glob CORNER: dict[str, any] = {
    "shop": "Corner Store 24",
    "date": "2026-06-11",
    "lines": [
        {"thing": "Milk 1L", "quantity": 1, "price": 1.45, "category": "FOOD"},
        {"thing": "Cola 2L", "quantity": 2, "price": 1.89, "category": "DRINK"},
    ],
};

obj Ran {
    has status: int,
        out: str,
        err: str;
}

def in_folder(folder: str, argv: list[str]) -> Ran {
    home = os.getcwd();
    out = io.StringIO();
    err = io.StringIO();
    (real_out, real_err) = (sys.stdout, sys.stderr);
    os.chdir(folder);
    sys.stdout = out;
    sys.stderr = err;
    try {
        status = run(argv);
    } finally {
        sys.stdout = real_out;
        sys.stderr = real_err;
        os.chdir(home);
    }
    return Ran(status=status, out=out.getvalue(), err=err.getvalue());
}

def photo_in(folder: str, name: str) -> str {
    path = os.path.join(folder, name);
    with open(path, "wb") as f {
        f.write(b"\x89PNG\r\n\x1a\n" + b"\x00" * 200);
    }
    return path;
}

test "help explains the program and each command" {
    folder = tempfile.mkdtemp();
    top = in_folder(folder, ["--help"]);
    assert top.status == 0;
    assert "receipt" in top.out and "Exit status" in top.out;
    for command in ["add", "shops", "receipts", "spent", "where", "delete", "ask"] {
        ran = in_folder(folder, [command, "--help"]);
        assert ran.status == 0, command;
        assert f"usage: receiptbox {command}" in ran.out, command;
    }
}

test "a wrong command line exits 2" {
    folder = tempfile.mkdtemp();
    for argv in [
        [],
        ["frob"],
        ["add"],
        ["spent", "--month", "May"],
        ["spent", "--month", "2026-13"],
        ["spent", "--by", "colour"],
        ["delete"],
        ["delete", "first"],
        ["where"],
    ] {
        ran = in_folder(folder, argv);
        assert ran.status == 2, argv;
        assert "usage:" in ran.err, argv;
    }
}

test "an empty folder has nothing, and a wrong name exits 1" {
    folder = tempfile.mkdtemp();
    assert "No receipts yet" in in_folder(folder, ["receipts"]).out;
    assert in_folder(folder, ["spent"]).out.strip() == "Spent: 0.00";
    assert in_folder(folder, ["where", "milk"]).status == 1;
    gone = in_folder(folder, ["delete", "4"]);
    assert gone.status == 1 and "no receipt #4" in gone.err;
    assert not os.path.exists(os.path.join(folder, "receiptbox.json"));
}

test "photos are read, kept in the folder, and answered from in later runs" {
    folder = tempfile.mkdtemp();
    kept_key = os.environ.get("OPENAI_API_KEY", "");
    os.environ["OPENAI_API_KEY"] = "sk-test-never-sent";
    model = Receipts(answers=[GREENLEAF, CORNER]);
    reader = model;
    added = in_folder(folder, ["add", photo_in(folder, "a.png"), photo_in(folder, "b.png")]);
    os.environ["OPENAI_API_KEY"] = kept_key;
    assert added.status == 0, added.err;
    assert model.asked == 2;
    assert "Kept receipt #1: Greenleaf Market, 2026-05-03, 8.12" in added.out;
    assert "Kept receipt #2: Corner Store 24, 2026-06-11, 5.23" in added.out;
    with open(os.path.join(folder, "receiptbox.json")) as f {
        kept: dict[str, any] = json.load(f);
    }
    assert [r["shop"] for r in kept["receipts"]] == ["Greenleaf Market", "Corner Store 24"];
    shops = in_folder(folder, ["shops"]).out;
    assert "Corner Store 24" in shops and "Greenleaf Market" in shops;
    assert "Spent in 2026-05: 8.12" in in_folder(folder, ["spent", "--month", "2026-05"]).out;
    split = in_folder(folder, ["spent", "--by", "category"]).out.splitlines();
    assert split == ["Spent: 13.35", "  drink      6.77", "  food       3.83", "  household  2.75"];
    where = in_folder(folder, ["where", "MILK 1l"]).out;
    assert "Milk 1L (food)" in where;
    assert where.index("Greenleaf Market") < where.index("Corner Store 24");
    assert "1.19" in where and "1.45" in where;
}

test "deleting a receipt keeps what other receipts mention" {
    folder = tempfile.mkdtemp();
    os.environ["JAC_LLM_ADDRESS"] = "http://127.0.0.1:9/v1";
    reader = Receipts(answers=[GREENLEAF, CORNER]);
    in_folder(folder, ["add", photo_in(folder, "a.png"), photo_in(folder, "b.png")]);
    os.environ["JAC_LLM_ADDRESS"] = "";
    deleted = in_folder(folder, ["delete", "2"]);
    assert deleted.status == 0;
    assert "Deleted receipt #2: Corner Store 24" in deleted.out;
    assert "Corner Store 24" not in in_folder(folder, ["shops"]).out;
    assert in_folder(folder, ["where", "Cola 2L"]).status == 1;
    milk = in_folder(folder, ["where", "Milk 1L"]);
    assert milk.status == 0 and "Corner Store 24" not in milk.out;
    assert in_folder(folder, ["delete", "2"]).status == 1;
}

test "a refused photo exits 1 and nothing is read" {
    folder = tempfile.mkdtemp();
    model = Receipts(answers=[GREENLEAF]);
    reader = model;
    with open(os.path.join(folder, "notes.txt"), "w") as f {
        f.write("not a photo");
    }
    ran = in_folder(folder, ["add", photo_in(folder, "a.png"), "notes.txt"]);
    assert ran.status == 1;
    assert "notes.txt: not a PNG or JPEG photo" in ran.err;
    assert model.asked == 0;
    assert not os.path.exists(os.path.join(folder, "receiptbox.json"));
}

test "a model that cannot be used exits 3 in one line" {
    folder = tempfile.mkdtemp();
    kept_key = os.environ.get("OPENAI_API_KEY", "");
    os.environ["OPENAI_API_KEY"] = "";
    os.environ["JAC_LLM_ADDRESS"] = "";
    ran = in_folder(folder, ["add", photo_in(folder, "a.png")]);
    assert ran.status == 3;
    assert ran.err.strip().count("\n") == 0 and "no API key" in ran.err;
    os.environ["OPENAI_API_KEY"] = "sk-test-never-sent";
    reader = Receipts(answers=[{"shop": "Corner Store 24", "date": "soon", "lines": []}]);
    ran = in_folder(folder, ["add", photo_in(folder, "a.png")]);
    os.environ["OPENAI_API_KEY"] = kept_key;
    assert ran.status == 3;
    assert "doesn't fit" in ran.err and ran.err.strip().count("\n") == 0;
}

test "a box file that cannot be read exits 1" {
    folder = tempfile.mkdtemp();
    with open(os.path.join(folder, "receiptbox.json"), "w") as f {
        f.write("[1, 2");
    }
    ran = in_folder(folder, ["shops"]);
    assert ran.status == 1 and "not a receipt box" in ran.err, repr((ran.status, ran.out, ran.err));
}
