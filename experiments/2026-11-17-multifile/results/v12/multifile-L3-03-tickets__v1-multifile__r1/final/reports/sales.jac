import store.state;

def revenue(code: str) -> int {
    total = 0;
    for ticket in store.state.tickets.values() {
        if ticket.event_code == code {
            total += ticket.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names: list[str] = [];
    for ticket in store.state.tickets.values() {
        if ticket.event_code == code {
            names.append(ticket.holder);
        }
    }
    names.sort();
    return names;
}
