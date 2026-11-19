"""Implementations for the shopping list frontend component."""

impl app.loadItems -> None {
    result = root spawn ListItems();
    items = result.reports;
}

impl app.addItem(e: FormEvent) -> None {
    e.preventDefault();
    if not name.strip() {
        return;
    }
    result = root spawn AddItem(name=name);
    items = items + [result.reports[0]];
    name = "";
}

impl app.removeItem(id: str) -> None {
    root spawn RemoveItem(id=id);
    items = [item for item in items if item.id != id];
}
