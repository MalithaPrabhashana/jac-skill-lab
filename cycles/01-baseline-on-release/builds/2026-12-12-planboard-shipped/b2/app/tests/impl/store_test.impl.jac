impl problems(
    items: list[dict[str, any]], people: list[any] = ["Ann"], teams: list[any] = []
) -> list[str] {
    record: dict[str, any] = {
        "name": "P",
        "start": "2026-01-05",
        "people": people,
        "teams": teams,
        "items": items,
    };
    return read_plan(json.dumps(record)).problems;
}
