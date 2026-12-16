impl week_plan -> WeekView {
    return week_view();
}

impl plan_recipe(day: str, recipe_id: str, servings: int) -> WeekView {
    plan_meal(day, recipe_id, servings);
    return week_view();
}

impl set_plan_servings(id: str, servings: int) -> WeekView {
    resize_meal(id, servings);
    return week_view();
}

impl unplan(id: str) -> WeekView {
    unplan_meal(id);
    return week_view();
}

impl clear_week -> WeekView {
    clear_plan();
    return week_view();
}
