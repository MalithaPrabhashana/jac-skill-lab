import os;

def scratch(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "no file is no receipts" {
    load(scratch("none.json"));
    assert all_receipts() == [];
}

test "what is saved is loaded again as it was" {
    path = scratch("kept.json");
    add_receipt(
        "Greenleaf Market",
        "2026-05-03",
        [
            Bought(thing="Milk 1L", category=category_of("food"), qty=2.0, price=119, amount=238),
            Bought(
                thing="Dish soap", category=category_of("household"), qty=1.0, price=275, amount=275
            ),
        ],
        photo="greenleaf.png",
        digest="abc",
    );
    add_receipt("Corner Store 24", "2026-05-11", [], num=5);
    save(path);
    before = [receipt_record(r) for r in all_receipts()];
    for r in all_receipts() {
        delete_receipt(r.num);
    }
    assert all_receipts() == [];
    load(path);
    assert [receipt_record(r) for r in all_receipts()] == before;
    assert [r.num for r in all_receipts()] == [1, 5];
    assert [i.category.name for i in [root --> [?:Item]]] == ["FOOD", "HOUSEHOLD"];
}

test "a file that is not Receiptbox's is refused" {
    path = scratch("bad.json");
    with open(path, "w") as f {
        f.write("{\"receipts\": [{\"shop\": 1}]}");
    }
    try {
        load(path);
        assert False, "not refused";
    } except Refused as e {
        assert "is not a file Receiptbox can read" in str(e);
    }
    with open(path, "w") as f {
        f.write("not json");
    }
    try {
        load(path);
        assert False, "not refused";
    } except Refused {}
}
