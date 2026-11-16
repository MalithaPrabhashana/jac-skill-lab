node Room {
    has name: str;
    has gold: int = 0;
}

edge Door: Room --> Room {
    has locked: bool = False;
    has key: str = "";
}

def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None {
    a +>:Door(locked=locked, key=key):+> b;
}

def open_exits(r: Room) -> list[str] {
    rooms = [r ->:Door:locked == False:->];
    names = list(set([room.name for room in rooms]));
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    rooms = [r <-:Door:<-];
    names = set();
    for s in rooms {
        if s != r {
            names.add(s.name);
        }
    }
    return sorted(list(names));
}

walker Looter {
    has keys: list[str] = [];
    has total: int = 0;
    has seen: list[Room] = [];

    can look with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        self.total += here.gold;
        allowed_keys = self.keys;
        visit [here ->:Door:locked == False:->];
        visit [here ->:Door:locked == True, key in allowed_keys:->];
    }
}

def loot(start: Room, keys: list[str]) -> int {
    result = start spawn Looter(keys=keys);
    return result.total;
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
    count = len([edge r <-->]);
    del [edge r <-->];
    return count;
}

with entry:__main__ {
    a = Room(name="Entrance", gold=0);
    b = Room(name="Hall", gold=10);
    c = Room(name="Vault", gold=50);

    door(a, b);
    door(b, c, locked=True, key="golden");
    door(c, a);

    print(open_exits(a));
    print(entrances(b));
    print(loot(a, []));
    print(loot(a, ["golden"]));
    print(unlock(b, "golden"));
    print(loot(a, []));
    print(brick_up(b));
}
