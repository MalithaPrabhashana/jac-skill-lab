import from store.state { tickets }

def revenue(code: str) -> int {
    total = 0;
    for t in tickets.values() {
        if (t.event_code == code) {
            total += t.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names = [];
    for t in tickets.values() {
        if (t.event_code == code) {
            names.append(t.holder);
        }
    }
    return sorted(names);
}
