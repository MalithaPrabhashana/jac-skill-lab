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
    seen: dict[str, bool] = {};
    for n in [r ->:Door:locked == False:->] {
        seen[n.name] = True;
    }
    return sorted(seen.keys());
}

def entrances(r: Room) -> list[str] {
    seen: dict[str, bool] = {};
    for n in [r <-:Door:<-] {
        if jid(n) != jid(r) {
            seen[n.name] = True;
        }
    }
    return sorted(seen.keys());
}

walker LootWalker {
    has keys: list[str] = [];
    has visited: dict[str, bool] = {};
    has total: int = 0;

    can on_room with Room entry {
        if jid(here) in self.visited {
            skip;
        }
        self.visited[jid(here)] = True;
        self.total += here.gold;

        for n in [here ->:Door:locked == False:->] {
            visit n;
        }
        for k in self.keys {
            for n in [here ->:Door:locked == True, key == k:->] {
                visit n;
            }
        }
    }
}

def loot(start: Room, keys: list[str]) -> int {
    result = start spawn LootWalker(keys=keys);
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
    seen: dict[str, bool] = {};
    for e in [edge r ->:Door:->] {
        seen[jid(e)] = True;
    }
    for e in [edge r <-:Door:<-] {
        seen[jid(e)] = True;
    }
    count = len(seen);
    del [edge r ->:Door:->];
    del [edge r <-:Door:<-];
    return count;
}

with entry:__main__ {
    hall = Room(name="hall", gold=5);
    vault = Room(name="vault", gold=50);
    cell = Room(name="cell", gold=0);

    door(hall, vault, locked=True, key="gold key");
    door(vault, hall);
    door(hall, cell);
    door(cell, hall, locked=True, key="cell key");

    print("open exits of hall:", open_exits(hall));
    print("entrances of vault:", entrances(vault));
    print("loot without keys:", loot(hall, []));
    print("loot with gold key:", loot(hall, ["gold key"]));

    unlocked = unlock(hall, "gold key");
    print("unlocked doors:", unlocked);
    print("loot after unlock:", loot(hall, []));

    removed = brick_up(cell);
    print("doors removed bricking up cell:", removed);
    print("entrances of hall after brick up:", entrances(hall));
}
