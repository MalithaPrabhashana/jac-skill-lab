impl dates(planned: Schedule) -> dict[str, tuple[str, str]] {
    return {
        s.item.name: (str(s.first(planned.calendar)), str(s.last(planned.calendar)))
        for s in planned.slots
    };
}

impl longest(planned: Schedule) -> list[str] {
    return [s.item.name for s in planned.slots if s.slack == 0];
}
