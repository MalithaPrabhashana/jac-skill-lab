node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

walker Explorer {
    has keys: list[str];
    has seen: list[Room] = [];

    can enter with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Door:locked == False:->];
        visit [here ->:Door:key in self.keys:->];
    }
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door(locked=locked, key=key):+> b;
}

def open_exits(r: Room) -> list[str] {
    return sorted(set([x.name for x in [r ->:Door:locked == False:->]]));
}

def entrances(r: Room) -> list[str] {
    return sorted(set([x.name for x in [r <-:Door:<-] if x != r]));
}

def loot(start: Room, keys: list[str]) -> int {
    w = Explorer(keys=keys);
    start spawn w;
    return sum([r.gold for r in w.seen if r != start]);
}

def unlock(r: Room, key: str) -> int {
    n = 0;
    for d in [edge r ->:Door:->] {
        if d.locked and d.key == key {
            d.locked = False;
            n += 1;
        }
    }
    return n;
}

def brick_up(r: Room) -> int {
    n = len([edge r ->:Door:->]);
    del [edge r ->:Door:->];
    n += len([edge r <-:Door:<-]);
    del [edge r <-:Door:<-];
    return n;
}

with entry:__main__ {
    hall = Room(name="Hall", gold=5);
    vault = Room(name="Vault", gold=100);
    door(hall, vault, locked=True, key="iron");
    print(loot(hall, []), loot(hall, ["iron"]), open_exits(hall));
}
