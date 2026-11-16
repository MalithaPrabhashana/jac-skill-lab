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
    has visited: set = set();
    has total: int = 0;

    can collect with Room entry {
        if here.name in self.visited {
            disengage;
        }
        self.visited.add(here.name);
        self.total += here.gold;
        for e in [here ->:Door:->] {
            print("considering edge to", e.name);
        }
        visit [here ->:Door:locked == False:->];
        for d in [here --> here]{
        }
        for n in [here ->:Door:->] {
        }
        edges = [here edge ->:Door:->];
        for ed in edges {
            if ed.locked and ed.key in self.keys {
                visit [ed ->];
            }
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
    door(r1, r2);
    door(r1, r3, locked=True, key="gold");
    door(r3, r1);
    print(loot(r1, []));
    print(loot(r1, ["gold"]));
}
