impl refusal(item: Item, other: Item) -> str {
    try {
        wait_for(item, other, 0, "");
    } except PlanError as e {
        return str(e);
    }
    return "";
}

impl written(doc: any) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "edited.json");
    with open(path, "w") as f {
        f.write(json.dumps(doc));
    }
    return path;
}

impl edited(items: list[dict[str, any]]) -> str {
    held: list[any] = [i for i in items];
    return written({"project": "P", "start": "2026-01-05", "people": ["Ann"], "items": held});
}

impl task(name: str, others: list[str]) -> dict[str, any] {
    waits: list[any] = [];
    for o in others {
        waits.append({"item": o});
    }
    return {"name": name, "kind": "task", "estimate": 1, "waits_for": waits};
}
