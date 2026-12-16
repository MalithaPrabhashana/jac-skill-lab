impl DayCard(
    day: PlanDay,
    recipes: list[RecipeSummary],
    onAdd: Callable[[int, str, int], any],
    onChange: Callable[[PlanItem, int, int], any],
    onRemove: Callable[[PlanItem], any],
) -> JsxElement {
    has pick: str = "";
    has servings: str = "2";

    async def add(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if pick == "" or isNaN(count) or count < 1 {
            return;
        }
        await onAdd(day.day, pick, count);
        pick = "";
    }

    def set_servings(it: PlanItem, e: any) {
        count = parseInt(e.target.value);
        if not isNaN(count) and count >= 1 and count != it.servings {
            onChange(it, day.day, count);
        }
    }

    def move_to(it: PlanItem, e: any) {
        target = parseInt(e.target.value);
        if target != day.day {
            onChange(it, target, it.servings);
        }
    }

    return <div className={"card day" + (" empty-day" if len(day.items) == 0 else "")}>
        <div className="row between day-head">
            <h3>{day.name}</h3>
            {<span className="muted">{money(day.cost)}</span> if len(day.items) > 0 else None}
        </div>
        <ul className="list meals">
            {[
                <li key={it.id}>
                    <div className="stack tight grow">
                        <Link to={"/recipe/" + it.recipe_id}>{it.recipe_name}</Link>
                        <div className="row nowrap small-controls">
                            <input
                                key={it.id + String(it.servings)}
                                type="number"
                                min="1"
                                step="1"
                                className="servings-input"
                                aria-label={"Servings of " + it.recipe_name}
                                defaultValue={String(it.servings)}
                                onBlur={lambda (e: any) { set_servings(it, e); }}
                                onKeyDown={lambda (e: any) {
                                    if e.key == "Enter" {
                                        set_servings(it, e);
                                    }
                                }}
                            />
                            <span className="muted">servings · {money(it.cost)}</span>
                        </div>
                    </div>
                    <div className="stack tight end">
                        <select
                            className="move"
                            aria-label="Move to day"
                            value={String(day.day)}
                            onChange={lambda (e: any) { move_to(it, e); }}
                        >
                            {[
                                <option key={n} value={String(n)}>{name[:3]}</option>
                                for (n, name) in enumerate(DAYS)
                            ]}
                        </select>
                        <button
                            className="btn ghost small danger"
                            aria-label={"Remove " + it.recipe_name}
                            onClick={lambda { onRemove(it) }}
                        >✕</button>
                    </div>
                </li>
                for it in day.items
            ]}
        </ul>
        {<form className="add-meal" onSubmit={add}>
            <select
                aria-label={"Recipe for " + day.name}
                value={pick}
                onChange={lambda (e: any) { pick = e.target.value; }}
            >
                <option value="">+ Add a recipe…</option>
                {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
            </select>
            {<div className="row nowrap">
                <input
                    type="number"
                    min="1"
                    step="1"
                    className="servings-input"
                    aria-label="Servings"
                    value={servings}
                    onInput={lambda (e: any) { servings = e.target.value; }}
                />
                <span className="muted">servings</span>
                <button className="btn primary small" type="submit">Add</button>
            </div>
                if pick != ""
                else None}
        </form>
            if len(recipes) > 0
            else None}
    </div>;
}

impl page -> JsxPage {
    has plan: WeekPlan | None = None;
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has action_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            plan = await week_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = "Could not load your week plan: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(day: int, recipe_id: str, servings: int) {
        action_error = "";
        try {
            plan = await add_to_plan(day, recipe_id, servings);
        } except RemoteError as err {
            action_error = err.detail;
        }
    }

    async def change(it: PlanItem, day: int, servings: int) {
        action_error = "";
        try {
            plan = await change_plan_entry(it.id, day, servings);
        } except RemoteError as err {
            action_error = err.detail;
        }
    }

    async def remove(it: PlanItem) {
        action_error = "";
        try {
            plan = await remove_from_plan(it.id);
        } except RemoteError as err {
            action_error = err.detail;
        }
    }

    async def clear_all {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        action_error = "";
        try {
            plan = await clear_plan();
        } except RemoteError as err {
            action_error = err.detail;
        }
    }

    if plan is None {
        return <section className="page">
            <div className="page-head"><h1>Week plan</h1></div>
            {<Loading label="Loading your week…" /> if loading else None}
            <Notice message={load_error} onRetry={load} />
        </section>;
    }
    w: WeekPlan = plan;
    return <section className="page">
        <div className="page-head row between">
            <div>
                <h1>Week plan</h1>
                <p
                    className="muted"
                >Put recipes on the days of the week. The shopping list adds up everything they need.</p>
            </div>
            <div className="actions">
                <Link to="/shopping" className="btn primary">🛒 Shopping list</Link>
                {<button className="btn ghost danger" onClick={clear_all}>Clear week</button>
                    if w.meals > 0
                    else None}
            </div>
        </div>
        <div className="card stats">
            <div className="stat">
                <span className="muted">Meals planned</span>
                <strong>{w.meals}</strong>
            </div>
            <div className="stat">
                <span className="muted">Week's cost</span>
                <strong>{money(w.total_cost)}</strong>
            </div>
        </div>
        <Notice message={load_error} onRetry={load} />
        <Notice message={action_error} />
        {<p className="notice warn">You have no recipes yet. <Link
                to="/recipes"
            >Create one</Link> to plan your week.</p>
            if len(recipes) == 0
            else None}
        <div className="week">
            {[
                <DayCard
                    key={d.day}
                    day={d}
                    recipes={recipes}
                    onAdd={add}
                    onChange={change}
                    onRemove={remove}
                />
                for d in w.days
            ]}
        </div>
    </section>;
}
