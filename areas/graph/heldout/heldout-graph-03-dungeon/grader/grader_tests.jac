import from main { Room, door, open_exits, entrances, loot, unlock, brick_up }

test "open exits skip locked doors and repeat names" {
    a = Room(name="a"); b = Room(name="b"); c = Room(name="c"); d = Room(name="d");
    door(a, c); door(a, b); door(a, b); door(a, d, locked=True, key="k"); door(d, a);
    assert open_exits(a) == ["b", "c"];
    assert open_exits(b) == [];
}

test "entrances look backwards, locked or not" {
    a = Room(name="a"); b = Room(name="b"); c = Room(name="c"); x = Room(name="x");
    door(b, x, locked=True, key="k"); door(a, x); door(a, x); door(x, c); door(x, x);
    assert entrances(x) == ["a", "b"];
    assert entrances(c) == ["x"];
}

test "loot counts start and open rooms" {
    a = Room(name="a", gold=1); b = Room(name="b", gold=10); c = Room(name="c", gold=100);
    door(a, b); door(b, c, locked=True, key="gold");
    assert loot(a, []) == 11;
    assert loot(c, []) == 100;
}

test "loot uses only matching keys" {
    a = Room(name="a", gold=1); b = Room(name="b", gold=10); c = Room(name="c", gold=100); d = Room(name="d", gold=1000);
    door(a, b, locked=True, key="red"); door(a, c, locked=True, key="blue"); door(c, d);
    assert loot(a, ["blue"]) == 1101;
    assert loot(a, ["red", "blue"]) == 1111;
    assert loot(a, ["green"]) == 1;
}

test "loot through loops counts each room once" {
    a = Room(name="a", gold=1); b = Room(name="b", gold=10); c = Room(name="c", gold=100);
    door(a, b); door(b, c); door(c, a); door(a, c); door(c, c); door(b, a, locked=True, key="k");
    assert loot(a, ["k"]) == 111;
    assert loot(b, []) == 111;
}

test "unlock only matching locked doors out of the room" {
    a = Room(name="a"); b = Room(name="b", gold=5); c = Room(name="c", gold=7); d = Room(name="d");
    door(a, b, locked=True, key="k"); door(a, c, locked=True, key="j"); door(d, a, locked=True, key="k"); door(a, d, key="k");
    assert unlock(a, "k") == 1;
    assert open_exits(a) == ["b", "d"];
    assert loot(a, []) == 5;
    assert unlock(a, "k") == 0;
    assert open_exits(d) == [];
}

test "brick up removes doors both ways, each once" {
    a = Room(name="a"); r = Room(name="r"); b = Room(name="b"); c = Room(name="c");
    door(a, r); door(r, b, locked=True, key="k"); door(r, r); door(b, r); door(a, c);
    assert brick_up(r) == 4;
    assert entrances(r) == [] and open_exits(r) == [];
    assert open_exits(a) == ["c"];
    assert brick_up(r) == 0;
}
