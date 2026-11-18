import from store.state { tickets_by_id }

def revenue(code: str) -> int {
    total = 0;
    for ticket in tickets_by_id.values() {
        if ticket.event_code == code {
            total += ticket.price;
        }
    }
    return total;
}

def holders(code: str) -> list[str] {
    names: list[str] = [];
    for ticket in tickets_by_id.values() {
        if ticket.event_code == code {
            names.append(ticket.holder);
        }
    }
    return sorted(names);
}
