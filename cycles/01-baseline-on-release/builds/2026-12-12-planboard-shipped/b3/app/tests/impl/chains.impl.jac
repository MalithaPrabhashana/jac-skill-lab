impl steps(reached: list[Reached]) -> list[tuple[str, int]] {
    return [(r.item.name, r.steps) for r in reached];
}

impl blocked_by(item: Item) -> list[tuple[str, int]] {
    return steps((item spawn BlockedBy()).reports);
}

impl impact(item: Item) -> list[tuple[str, int]] {
    return steps((item spawn Impact()).reports);
}

impl unowned(item: Item) -> str {
    found = (item spawn Unowned()).found;
    return found.item.name if found is not None else "";
}
