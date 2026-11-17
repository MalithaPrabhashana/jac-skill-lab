import store.state as state;

def revenue(code: str) -> int {
    total: int = 0;
    for t in state.tickets.values() {
        if t.event_code == code {
            total += t.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names: list[str] = [];
    for t in state.tickets.values() {
        if t.event_code == code {
            names.append(t.holder);
        }
    }
    return sorted(names);
}
