impl problems_of(items: list[any]) -> list[str] {
    return check_plan({
        "project": "t",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [],
        "items": items,
    }).problems;
}

impl has_problem(found: list[str], part: str) -> bool {
    return any([part in p for p in found]);
}
