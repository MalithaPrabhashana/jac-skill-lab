impl day_node(called: str) -> Day {
    found = [root --> [?:Day, name == called]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Day(name=called);
}

impl find_entry(id: str) -> PlanItem | None {
    for d in [root --> [?:Day]] {
        for item in [d ->:Holds:->] {
            if jid(item) == id {
                return item;
            }
        }
    }
    return None;
}

impl get_plan -> list[PlanDay] {
    week: list[PlanDay] = [];
    for day_name in DAYS {
        entries: list[PlanEntry] = [];
        for d in [root --> [?:Day, name == day_name]] {
            for item in [d ->:Holds:->] {
                dishes = [item ->:Cooks:->];
                if len(dishes) > 0 {
                    r = dishes[0];
                    entries.append(
                        PlanEntry(
                            id=jid(item),
                            recipe_id=jid(r),
                            recipe=r.name,
                            servings=item.servings,
                            cost=batch_cost(r) * item.servings / max(r.servings, 1),
                        ),
                    );
                }
            }
        }
        week.append(PlanDay(day=day_name, entries=entries, cost=sum([e.cost for e in entries])));
    }
    return week;
}

impl plan_recipe(day: str, recipe_id: str, servings: float) -> Outcome {
    if day not in DAYS {
        return Outcome(ok=False, message="Pick a day of the week.");
    }
    if servings <= 0 {
        return Outcome(ok=False, message="Plan at least some servings.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    item = day_node(day) +>:Holds:+> PlanItem(servings=servings);
    item +>:Cooks:+> r;
    return Outcome(ok=True, message=f"{r.name} on {day}.", id=jid(item));
}

impl change_servings(entry_id: str, servings: float) -> Outcome {
    if servings <= 0 {
        return Outcome(ok=False, message="Plan at least some servings, or remove the dish.");
    }
    item = find_entry(entry_id);
    if item is None {
        return Outcome(ok=False, message="That dish is no longer in your plan.");
    }
    item.servings = servings;
    return Outcome(ok=True, message="Servings changed.", id=entry_id);
}

impl unplan(entry_id: str) -> Outcome {
    item = find_entry(entry_id);
    if item is None {
        return Outcome(ok=False, message="That dish is no longer in your plan.");
    }
    remove(item);
    return Outcome(ok=True, message="Removed from the plan.");
}

impl clear_plan -> Outcome {
    count = 0;
    for d in [root --> [?:Day]] {
        for item in [d ->:Holds:->] {
            remove(item);
            count += 1;
        }
    }
    return Outcome(
        ok=True, message=f"Cleared {count} dish{'' if count == 1 else 'es'} from the week."
    );
}

impl shopping_list -> ShoppingList {
    amounts: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    needed_by: dict[str, list[str]] = {};
    dishes = 0;
    for d in [root --> [?:Day]] {
        for item in [d ->:Holds:->] {
            for r in [item ->:Cooks:->] {
                dishes += 1;
                mine: dict[str, float] = {};
                add_amounts(r, item.servings / max(r.servings, 1), mine, seen);
                for (key, amount) in mine.items() {
                    amounts[key] = amounts.get(key, 0.0) + amount;
                    names = needed_by.get(key, []);
                    if r.name not in names {
                        needed_by[key] = names + [r.name];
                    }
                }
            }
        }
    }
    lines: list[ShoppingLine] = [];
    for (key, amount) in amounts.items() {
        ing = seen[key];
        lines.append(
            ShoppingLine(
                id=key,
                name=ing.name,
                qty=amount,
                unit=ing.unit,
                price=ing.price,
                cost=amount * ing.price,
                for_dishes=sorted(needed_by.get(key, [])),
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(
        lines=lines,
        total=sum([l.cost for l in lines]),
        dishes=dishes,
        unpriced=[l.name for l in lines if l.price <= 0.0],
    );
}
