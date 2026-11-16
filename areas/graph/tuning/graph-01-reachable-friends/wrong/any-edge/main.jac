node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker Reach {
    has seen: list[Person] = [];

    can step with Person entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [-->];
    }
}

# Plausible mistake: follows every outgoing edge, not only Friend edges.
def count_reachable(start: Person) -> int {
    w = Reach();
    start spawn w;
    return len(w.seen) - 1;
}
