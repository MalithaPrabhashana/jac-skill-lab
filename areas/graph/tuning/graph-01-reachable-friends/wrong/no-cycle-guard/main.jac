node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker Reach {
    has seen: list[Person] = [];

    can step with Person entry {
        self.seen.append(here);
        visit [->:Friend:->];
    }
}

# Plausible mistake: no visited guard, so cycles and diamonds overcount or never end.
def count_reachable(start: Person) -> int {
    w = Reach();
    start spawn w;
    return len(w.seen) - 1;
}
