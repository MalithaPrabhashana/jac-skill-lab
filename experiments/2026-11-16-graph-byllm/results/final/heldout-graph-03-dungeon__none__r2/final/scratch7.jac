node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door:locked=locked, key=key:+> b;
}

walker LootWalker {
    has keys: list[str];
    has seen: set = set();
    has total: int = 0;

    can collect with Room entry {
        if here.name in self.seen {
            return;
        }
        self.seen.add(here.name);
        self.total += here.gold;
        nxt = [here ->:Door:->];
        eds = [edge here ->:Door:->];
        i = 0;
        for ed in eds {
            if (not ed.locked) or (ed.key in self.keys) {
                visit nxt[i];
            }
            i += 1;
        }
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    w spawn start;
    return w.total;
}

with entry {
    r1 = Room(name="A", gold=5);
    r2 = Room(name="B", gold=10);
    r3 = Room(name="C", gold=1);
    r4 = Room(name="D", gold=100);
    door(r1, r2);
    door(r2, r1);
    door(r1, r3, locked=True, key="gold");
    door(r3, r4);
    print(loot(r1, []));
    print(loot(r1, ["gold"]));
    print(loot(r1, ["other"]));
}
