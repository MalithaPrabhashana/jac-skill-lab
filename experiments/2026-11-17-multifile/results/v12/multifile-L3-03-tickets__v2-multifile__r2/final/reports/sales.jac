import store.state;

def revenue(code: str) -> int {
    total = 0;
    for t in store.state.tickets.values() {
        if t.event_code == code {
            total += t.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names = [];
    for t in store.state.tickets.values() {
        if t.event_code == code {
            names.append(t.holder);
        }
    }
    return sorted(names);
}
