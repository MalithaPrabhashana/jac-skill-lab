import from pantry { Item, AddItem, ListItems, UseItem }

def items_named(name: str) -> list[Item] {
    return [it for it in [root -->][?:Item] if it.name == name];
}

def add(name: str, qty: int) -> list[Item] {
    return (root spawn AddItem(name=name, qty=qty)).reports;
}

def use(item_id: str, qty: int) -> list[int] {
    return (root spawn UseItem(item_id=item_id, qty=qty)).reports;
}

test "AddItem attaches a new item to root and reports it" {
    reps = add("rice", 3);
    assert len(reps) == 1;
    assert isinstance(reps[0], Item);
    assert reps[0].name == "rice" and reps[0].qty == 3;
    assert len(items_named("rice")) == 1;
}

test "AddItem trims and lowercases the name" {
    reps = add("  Olive Oil ", 2);
    assert reps[0].name == "olive oil";
    assert len(items_named("olive oil")) == 1;
}

test "AddItem merges into an existing item of the same name" {
    first = add("beans", 2);
    second = add("BEANS", 5);
    assert len(items_named("beans")) == 1;
    assert items_named("beans")[0].qty == 7;
    assert second[0].qty == 7;
    assert jid(second[0]) == jid(first[0]);
}

test "AddItem rejects a blank name or a quantity below 1" {
    before = len([root -->][?:Item]);
    assert add("   ", 4) == [];
    assert add("salt", 0) == [];
    assert add("salt", -2) == [];
    assert len([root -->][?:Item]) == before;
    assert len(items_named("salt")) == 0;
}

test "ListItems reports every item sorted by name" {
    add("zucchini", 1);
    add("apples", 4);
    add("milk", 2);
    reps = (root spawn ListItems()).reports;
    names = [it.name for it in reps];
    assert names == sorted(names);
    assert "apples" in names and "milk" in names and "zucchini" in names;
    assert len(reps) == len([root -->][?:Item]);
    for it in reps {
        assert isinstance(it, Item);
    }
}

test "UseItem lowers the quantity and reports what is left" {
    it = add("eggs", 6)[0];
    assert use(jid(it), 1) == [5];
    assert use(jid(it), 3) == [2];
    assert items_named("eggs")[0].qty == 2;
}

test "UseItem deletes the item when it runs out" {
    it = add("flour", 2)[0];
    assert use(jid(it), 2) == [0];
    assert len(items_named("flour")) == 0;
}

test "UseItem past zero deletes the item and reports 0" {
    it = add("sugar", 1)[0];
    assert use(jid(it), 5) == [0];
    assert len(items_named("sugar")) == 0;
}

test "UseItem with an unknown id reports -1" {
    it = add("tea", 3)[0];
    tid = jid(it);
    assert use(tid, 3) == [0];
    assert use(tid, 1) == [-1];
    assert use("no-such-id", 1) == [-1];
}

test "UseItem with a quantity below 1 reports -1 and changes nothing" {
    it = add("pasta", 4)[0];
    assert use(jid(it), 0) == [-1];
    assert items_named("pasta")[0].qty == 4;
}
