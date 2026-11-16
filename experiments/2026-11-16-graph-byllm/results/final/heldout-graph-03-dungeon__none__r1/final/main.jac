node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

walker LootWalker {
    has keys: list[str] = [];
    has total: int = 0;
    has seen: list[Room] = [];

    can collect with Room entry {
        if here in self.seen {
            return;
        }
        self.seen.append(here);
        self.total += here.gold;
        visit [here ->:Door:locked==False:->];
        visit [here ->:Door:key in self.keys:->];
    }
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door:locked=locked, key=key:+> b;
}

def open_exits(r: Room) -> list[str] {
    names = set();
    for n in [r ->:Door:locked==False:->] {
        names.add(n.name);
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names = set();
    for n in [r <-:Door:<-] {
        if n is not r {
            names.add(n.name);
        }
    }
    return sorted(names);
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    start spawn w;
    return w.total;
}

def unlock(r: Room, key: str) -> int {
    count = 0;
    for e in [edge r ->:Door:->] {
        if e.locked and e.key == key {
            e.locked = False;
            count += 1;
        }
    }
    return count;
}

def brick_up(r: Room) -> int {
    count = 0;
    for e in [edge r ->:Door:->] {
        del e;
        count += 1;
    }
    for e in [edge r <-:Door:<-] {
        del e;
        count += 1;
    }
    return count;
}

with entry {
    a = Room(name="a", gold=1);
    b = Room(name="b", gold=2);
    c = Room(name="c", gold=4);
    d = Room(name="d", gold=8);

    door(a, b);
    door(b, c, locked=True, key="k1");
    door(c, a);
    door(c, d, locked=True, key="k2");
    door(d, d);

    print("open_exits(a):", open_exits(a));
    print("entrances(c):", entrances(c));
    print("loot(a, []):", loot(a, []));
    print("loot(a, ['k1', 'k2']):", loot(a, ["k1", "k2"]));
    print("unlock(b, 'k1'):", unlock(b, "k1"));
    print("brick_up(c):", brick_up(c));
}
