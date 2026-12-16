test "a board round-trips through save and load" {
    path = os.path.join(os.getcwd(), "store_roundtrip.test.json");
    b = Board();
    shop = b.add("buy milk");
    cook = b.add("make soup");
    b.depend(cook.id, shop.id);
    b.complete(shop.id);
    save(path, b);

    loaded = load(path);
    os.remove(path);

    assert [t.title for t in loaded.all_tasks()] == ["buy milk", "make soup"];
    assert [t.title for t in loaded.ready()] == ["make soup"];
}

test "loading a path that does not exist gives an empty board" {
    path = os.path.join(os.getcwd(), "store_missing.test.json");
    assert not os.path.exists(path);
    assert load(path).all_tasks() == [];
}
