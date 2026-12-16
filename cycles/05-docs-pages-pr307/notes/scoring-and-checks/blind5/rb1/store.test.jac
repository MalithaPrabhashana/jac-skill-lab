import os;

glob MAY_GREEN: Reading = Reading(
         shop="Greenleaf Market",
         date="2026-05-03",
         lines=[
             ReadLine(thing="milk", qty=2.0, price=2.4, category=Category.DRINK),
             ReadLine(thing="bread", qty=1.0, price=2.1, category=Category.FOOD),
             ReadLine(thing="dish soap", qty=1.0, price=3.5, category=Category.HOUSEHOLD),
         ],
     ),
     MAY_CORNER: Reading = Reading(
         shop="Corner Store",
         date="2026-05-11",
         lines=[
             ReadLine(thing="Milk", qty=1.0, price=1.5, category=Category.DRINK),
             ReadLine(thing="batteries", qty=1.0, price=4.0, category=Category.HOUSEHOLD),
         ],
     ),
     JUNE_GREEN: Reading = Reading(
         shop="greenleaf market",
         date="2026-06-01",
         lines=[
             ReadLine(thing="milk", qty=1.0, price=1.1, category=Category.DRINK),
             ReadLine(thing="apples", qty=1.5, price=3.0, category=Category.FOOD),
         ],
     );

def fill {
    add_receipt(MAY_GREEN, photo="greenleaf-2026-05-03.png");
    add_receipt(MAY_CORNER, photo="cornerstore-2026-05-11.png");
    add_receipt(JUNE_GREEN, photo="greenleaf-2026-06-01.png");
}

def test_file(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

test "receipts added by hand are numbered and listed by date" {
    fill();
    rows = receipts_list();
    assert [r.number for r in rows] == [1, 2, 3];
    assert [r.shop for r in rows] == ["Greenleaf Market", "Corner Store", "Greenleaf Market"];
    assert rows[0].items == 3 and rows[0].total == 8.0;
    assert [r.number for r in receipts_list("2026-05")] == [1, 2];
}

test "a shop and a thing are one node however their name is written" {
    fill();
    shops = shops_list();
    assert [(s.name, s.receipts, s.spent) for s in shops] == [
        ("Corner Store", 1, 5.5),
        ("Greenleaf Market", 2, 12.1),
    ];
    milk = [t for t in things_list() if t.name == "milk"];
    assert len(milk) == 1 and milk[0].times == 3 and milk[0].category == "drink";
}

test "spent in all, in a month, by shop and by category" {
    fill();
    assert spending().total == 17.6;
    may = spending("2026-05", "shop");
    assert may.total == 13.5;
    assert [(x.name, x.spent) for x in may.shares] == [
        ("Greenleaf Market", 8.0),
        ("Corner Store", 5.5),
    ];
    kinds = {x.name: x.spent for x in spending(group="category").shares};
    assert kinds == {"drink": 5.0, "food": 5.1, "household": 7.5};
    assert spending("2027-01").total == 0.0;
}

test "where gives each shop with the lowest and highest price for one" {
    fill();
    found = where_bought("MILK");
    assert len(found) == 1;
    paid = [(p.shop, p.lowest, p.highest, p.times) for p in found[0].shops];
    assert paid == [("Greenleaf Market", 1.1, 1.2, 2), ("Corner Store", 1.5, 1.5, 1)];
    assert [w.thing for w in where_bought("soap")] == ["dish soap"];
    assert where_bought("caviar") == [];
}

test "delete takes the receipt, its lines, and what only it mentioned" {
    fill();
    assert delete_receipt(2);
    assert [r.number for r in receipts_list()] == [1, 3];
    assert [s.name for s in shops_list()] == ["Greenleaf Market"];
    names = [t.name for t in things_list()];
    assert "batteries" not in names and "milk" in names;
    assert len([root --> [?:Receipt]]) == 2;
    assert spending().total == 12.1;
    assert not delete_receipt(2);
    assert delete_receipt(1);
    assert delete_receipt(3);
    assert shops_list() == [] and things_list() == [];
}

test "what is kept is read back the same, and numbers are not reused" {
    path = test_file("box.json");
    fill();
    delete_receipt(3);
    save_box(path);
    for r in [root --> [?:Receipt]] {
        assert delete_receipt(r.number);
    }
    assert receipts_list() == [];
    load_box(path);
    assert [(r.number, r.shop, r.total) for r in receipts_list()] == [
        (1, "Greenleaf Market", 8.0),
        (2, "Corner Store", 5.5),
    ];
    added = add_receipt(JUNE_GREEN);
    assert added.number == 4;
}

test "a missing file is an empty box" {
    load_box(test_file("none.json"));
    assert receipts_list() == [] and spending().total == 0.0;
}
