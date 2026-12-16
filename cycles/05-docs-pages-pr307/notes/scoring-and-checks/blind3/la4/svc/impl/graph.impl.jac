impl my_ingredient(id: str) -> Ingredient {
    found = jobj(id);
    if not isinstance(found, Ingredient) or found not in [root --> [?:Ingredient]] {
        raise RemoteRejected(detail="That ingredient is not in your larder.");
    }
    return found;
}

impl my_recipe(id: str) -> Recipe {
    found = jobj(id);
    if not isinstance(found, Recipe) or found not in [root --> [?:Recipe]] {
        raise RemoteRejected(detail="That recipe is not one of yours.");
    }
    return found;
}

impl clean_name(text: str, what: str) -> str {
    name = " ".join(text.split());
    if name == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(name) > 80 {
        raise RemoteRejected(detail=f"Keep the {what}'s name under 80 characters.");
    }
    return name;
}

impl is_ingredient(id: str) -> bool {
    return isinstance(jobj(id), Ingredient);
}

impl is_recipe(id: str) -> bool {
    return isinstance(jobj(id), Recipe);
}

impl day_node(called: str) -> Day {
    found = [root --> [?:Day, name == called]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Day(name=called);
}

impl planned_uses(d: Day) -> list[PlannedUse] {
    out: list[PlannedUse] = [];
    seen: set[str] = set();
    for r in [d ->:Planned:->] {
        if jid(r) not in seen {
            seen.add(jid(r));
            for e in [edge d ->:Planned:-> r] {
                out.append(PlannedUse(link=e, item=r));
            }
        }
    }
    return out;
}
