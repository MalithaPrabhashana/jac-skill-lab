impl plan_of(items: list[any], holidays: list[str] = [], start: str = "2027-01-04") -> Board {
    return board_from_json({
        "project": "t",
        "start": start,
        "holidays": holidays,
        "people": [],
        "teams": [],
        "items": items,
    });
}

impl task(called: str, days: int, waits: list[any] = []) -> dict[str, any] {
    return {"name": called, "kind": "task", "estimate": days, "waits": waits};
}

impl diamond -> Board {
    return plan_of([
        task("spec", 2),
        task("api", 3, [{"on": "spec"}]),
        task("ui", 4, [{"on": "spec"}]),
        task("tests", 2, [{"on": "api"}, {"on": "ui", "gap": 1, "reason": "cure"}]),
        {"name": "release", "kind": "milestone", "waits": [{"on": "tests"}]},
    ]);
}

impl slot_of(s: Schedule, called: str) -> Slot {
    for slot in s.slots {
        if slot.item.name == called {
            return slot;
        }
    }
    raise AssertionError(f"no slot for {called}");
}

impl span(s: Schedule, called: str) -> str {
    slot = slot_of(s, called);
    return f"{s.first_date(slot).isoformat()}..{s.last_date(slot).isoformat()}";
}
