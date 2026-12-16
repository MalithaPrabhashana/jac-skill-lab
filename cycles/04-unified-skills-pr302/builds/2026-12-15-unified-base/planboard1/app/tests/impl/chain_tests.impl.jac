impl task(called: str, days: int, waits: list[str] = [], lead: str = "") -> dict[str, any] {
    row: dict[str, any] = {
        "name": called,
        "kind": "task",
        "estimate": days,
        "waits": [{"on": w} for w in waits],
    };
    if lead {
        row["lead"] = lead;
    }
    return row;
}

impl board_of(items: list[any]) -> Board {
    return board_from_json({
        "project": "t",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [],
        "items": items,
    });
}

impl diamond -> Board {
    return board_of([
        task("spec", 2, lead="ann"),
        task("api", 3, ["spec"]),
        task("ui", 4, ["spec"], lead="ann"),
        task("tests", 2, ["api", "ui"]),
        {"name": "release", "kind": "milestone", "waits": [{"on": "tests"}, {"on": "spec"}]},
    ]);
}

impl pairs(found: list[Reached]) -> list[tuple[str, int]] {
    return [(r.item.name, r.steps) for r in found];
}
