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
    names: list[str] = [];
    for n in [r ->:Door:locked == False:->] {
        if n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

def entrances(r: Room) -> list[str] {
    names: list[str] = [];
    for n in [r <-:Door:<-] {
        if n.name != r.name and n.name not in names {
            names.append(n.name);
        }
    }
    return sorted(names);
}

walker LootWalker {
    has keys: list[str] = [];
    has seen: list[Room] = [];
    has total: int = 0;

    can step with Room entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        self.total += here.gold;
        next_rooms: list[Room] = [here ->:Door:locked == False:->];
        for k in self.keys {
            next_rooms.extend([here ->:Door:locked == True, key == k:->]);
        }
        visit next_rooms;
    }
}

def loot(start: Room, keys: list[str]) -> int {
    w = LootWalker(keys=keys);
    start spawn w;
    return w.total;
}

def unlock(r: Room, key: str) -> int {
    target: str = key;
    doors: list[Door] = [edge r ->:Door:locked == True, key == target:->];
    for d in doors {
        d.locked = False;
    }
    return len(doors);
}

def brick_up(r: Room) -> int {
    seen_edges: list[Door] = [];
    for e in [edge r ->:Door:->] {
        if e not in seen_edges {
            seen_edges.append(e);
        }
    }
    for e in [edge r <-:Door:<-] {
        if e not in seen_edges {
            seen_edges.append(e);
        }
    }
    count: int = len(seen_edges);
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return count;
}

with entry:__main__ {
    a = Room(name="Entrance", gold=0);
    b = Room(name="Hall", gold=10);
    c = Room(name="Vault", gold=50);
    door(a, b);
    door(b, c, locked=True, key="gold-key");
    door(c, a);

    print(open_exits(a));
    print(entrances(b));
    print(loot(a, []));
    print(loot(a, ["gold-key"]));
    print(unlock(b, "gold-key"));
    print(loot(a, []));
    print(brick_up(b));
}
