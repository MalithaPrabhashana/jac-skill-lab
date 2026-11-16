node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker ReachWalker {
    has seen: list[Person] = [];

    can step with Person entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Friend:->];
    }
}

def count_reachable(start: Person) -> int {
    w = ReachWalker();
    start spawn w;
    count = 0;
    for p in w.seen {
        if p != start {
            count += 1;
        }
    }
    return count;
}
