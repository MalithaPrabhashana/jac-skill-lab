import from store.state { tickets }

def revenue(code: str) -> int {
    return sum([t.price for t in tickets.values() if t.event_code == code]);
}

def holders(code: str) -> list[str] {
    names = [t.holder for t in tickets.values() if t.event_code == code];
    return sorted(names);
}
