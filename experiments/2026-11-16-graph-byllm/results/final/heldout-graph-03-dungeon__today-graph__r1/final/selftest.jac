import from main { Room, door, open_exits, entrances, loot, unlock, brick_up }

with entry:__main__ {
    a = Room(name="a", gold=3);
    b = Room(name="b", gold=7);

    door(a, a);
    door(a, b, locked=True, key="k");

    print("open_exits(a):", open_exits(a));
    print("entrances(a):", entrances(a));
    print("loot(a, []):", loot(a, []));
    print("loot(a, ['k']):", loot(a, ["k"]));

    removed = brick_up(a);
    print("brick_up(a) removed:", removed);
    print("open_exits(a) after brick_up:", open_exits(a));
    print("entrances(b) after brick_up:", entrances(b));
}
