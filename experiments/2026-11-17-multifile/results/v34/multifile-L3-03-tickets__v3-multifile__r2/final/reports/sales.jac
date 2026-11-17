import from store.state { tickets }

def revenue(code: str) -> int {
    total = 0;
    for (k, t) in tickets.items() {
        if (t.event_code == code) {
            total += t.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names = [];
    for (k, t) in tickets.items() {
        if (t.event_code == code) {
            names.append(t.holder);
        }
    }
    return sorted(names);
}
