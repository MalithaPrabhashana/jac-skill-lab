impl my_plan -> list[PlanItem] {
    return [root --> [?:PlanItem]];
}

impl plan_recipe(p: PlanItem) -> Recipe | None {
    found = [p ->:Plans:->];
    return found[0] if len(found) > 0 else None;
}

impl check_day(day: int) -> int {
    if day < 0 or day > 6 {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    return day;
}

impl check_plan_servings(servings: float) -> float {
    if servings <= 0.0 or servings > 1000.0 {
        raise RemoteRejected(detail="Servings must be more than zero.");
    }
    return servings;
}

impl week -> WeekPlan {
    costs: dict[str, float] = {};
    totals: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    needed_by: dict[str, list[str]] = {};
    days: list[PlanDay] = [];
    total = 0.0;
    for (n, name) in enumerate(DAYS) {
        meals: list[Meal] = [];
        for p in my_plan() {
            if p.day != n {
                continue;
            }
            r = plan_recipe(p);
            if r is None {
                continue;
            }
            cost = p.servings * total_cost(r, costs) / float(r.servings);
            total += cost;
            meals.append(
                Meal(
                    id=jid(p), recipe_id=jid(r), recipe_name=r.name, servings=p.servings, cost=cost
                ),
            );
            mine: dict[str, float] = {};
            expand(r, p.servings, mine, found, 0);
            for (key, amount) in mine.items() {
                totals[key] = totals.get(key, 0.0) + amount;
                if key not in needed_by {
                    needed_by[key] = [];
                }
                if r.name not in needed_by[key] {
                    needed_by[key].append(r.name);
                }
            }
        }
        days.append(PlanDay(day=n, name=name, meals=meals));
    }
    lines: list[ShoppingLine] = [];
    for (key, amount) in totals.items() {
        i = found[key];
        lines.append(
            ShoppingLine(
                id=key,
                name=i.name,
                unit=i.unit,
                quantity=amount,
                price=i.price,
                cost=amount * i.price,
                recipes=needed_by[key],
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return WeekPlan(days=days, shopping=lines, total=total);
}

impl get_plan -> WeekPlan {
    return week();
}

impl add_to_plan(day: int, recipe_id: str, servings: float) -> WeekPlan {
    r = find_recipe(recipe_id);
    p = root ++> PlanItem(day=check_day(day), servings=check_plan_servings(servings));
    p +>:Plans:+> r;
    return week();
}

impl update_plan_item(id: str, servings: float) -> WeekPlan {
    for p in my_plan() {
        if jid(p) == id {
            p.servings = check_plan_servings(servings);
            return week();
        }
    }
    raise RemoteRejected(detail="That meal is not on your plan.");
}

impl remove_from_plan(id: str) -> WeekPlan {
    for p in my_plan() {
        if jid(p) == id {
            remove(p);
            return week();
        }
    }
    raise RemoteRejected(detail="That meal is not on your plan.");
}

impl clear_plan -> WeekPlan {
    for p in my_plan() {
        remove(p);
    }
    return week();
}
