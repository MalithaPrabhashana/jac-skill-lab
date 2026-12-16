impl MealCard(meal: Meal, onServings: any, onRemove: any) -> JsxElement {
    has draft: str = qty(meal.servings);

    changed = draft.strip() != qty(meal.servings);

    return <div className="meal">
        <div className="meal-top">
            <Link to={"/recipe/" + meal.recipe_id}>{meal.recipe_name}</Link>
            <button
                className="small ghost meal-x"
                aria-label={"Remove " + meal.recipe_name}
                title="Remove"
                onClick={lambda -> any { onRemove(meal) }}
            >✕</button>
        </div>
        <div className="meal-bottom small-text muted">
            <input
                aria-label={"Servings of " + meal.recipe_name}
                inputMode="decimal"
                value={draft}
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            <span>serv.</span>
            {<button
                className="small primary"
                onClick={lambda -> any { onServings(meal, draft) }}
            >Save</button>
                if changed
                else <span className="meal-cost">{money(meal.cost)}</span>}
        </div>
    </div>;
}

impl page -> JsxPage {
    has plan: WeekPlan | None = None;
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has action_error: str = "";
    has pick: str = "";
    has day: str = "0";
    has servings: str = "2";
    has busy: bool = False;

    async def load {
        loading = True;
        error = "";
        try {
            plan = await get_plan();
            recipes = await list_recipes();
        } except RemoteError as e {
            error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        action_error = "";
        if pick == "" {
            action_error = "Choose a recipe to put on the plan.";
            return;
        }
        count = 0.0;
        try {
            count = float(servings.strip());
        } except Exception {
            action_error = "Servings must be a number.";
            return;
        }
        busy = True;
        try {
            plan = await add_to_plan(int(day), pick, count);
        } except RemoteError as err {
            action_error = problem(err);
        }
        busy = False;
    }

    async def set_servings(meal: Meal, draft: str) {
        action_error = "";
        count = 0.0;
        try {
            count = float(draft.strip());
        } except Exception {
            action_error = "Servings must be a number.";
            return;
        }
        try {
            plan = await update_plan_item(meal.id, count);
        } except RemoteError as err {
            action_error = problem(err);
        }
    }

    async def drop(meal: Meal) {
        action_error = "";
        try {
            plan = await remove_from_plan(meal.id);
        } except RemoteError as err {
            action_error = problem(err);
        }
    }

    async def clear {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        action_error = "";
        try {
            plan = await clear_plan();
        } except RemoteError as err {
            action_error = problem(err);
        }
    }

    if loading and plan is None {
        return <Loading />;
    }
    if plan is None {
        return <ErrorBox message={error or "The plan could not be loaded."} onRetry={load} />;
    }
    w = plan;
    meal_count = sum([len(d.meals) for d in w.days]);
    return <div>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    className="sub"
                >Put recipes on days, and Larder lists everything the week needs.</p>
            </div>
            {<button className="danger" onClick={clear}>Clear the week</button>
                if meal_count > 0
                else None}
        </div>
        <div className="card">
            {<p className="muted" style={{"margin": 0}}>You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> or <Link to="/import">import one with AI</Link> first.</p>
                if len(recipes) == 0
                else <form className="row" style={{"alignItems": "flex-end"}} onSubmit={add}>
                    <label className="field" style={{"flex": "3", "minWidth": "12rem"}}>Recipe
                        <select
                            name="plan-recipe"
                            value={pick}
                            onChange={lambda (e: any) { pick = e.target.value; }}
                        >
                            <option value="">Choose a recipe…</option>
                            {[
                                <option key={r.id} value={r.id}>{r.name} ({money(
                                        r.cost_per_serving
                                    )}/serving)</option>
                                for r in recipes
                            ]}
                        </select></label>
                    <label className="field">Day
                        <select
                            name="plan-day"
                            value={day}
                            onChange={lambda (e: any) { day = e.target.value; }}
                        >
                            {[
                                <option key={d} value={str(n)}>{d}</option>
                                for (n, d) in enumerate(DAYS)
                            ]}
                        </select></label>
                    <label className="field" style={{"maxWidth": "7rem"}}>Servings
                        <input
                            name="plan-servings"
                            inputMode="decimal"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <button className="primary" type="submit" disabled={busy}>
                        {"Adding…" if busy else "Add to plan"}
                    </button>
                </form>}
            {<div style={{"marginTop": "0.75rem"}}><ErrorBox message={action_error} /></div>
                if action_error != ""
                else None}
        </div>
        <div className="week" style={{"marginBottom": "1rem"}}>
            {[
                <div key={d.name} className="day">
                    <h3>{d.name}</h3>
                    {[
                        <MealCard
                            key={m.id + qty(m.servings)}
                            meal={m}
                            onServings={set_servings}
                            onRemove={drop}
                        />
                        for m in d.meals
                    ]}
                    {<span className="muted small-text">Nothing planned</span>
                        if len(d.meals) == 0
                        else None}
                </div>
                for d in w.days
            ]}
        </div>
        <div className="card">
            <div className="spread" style={{"marginBottom": "0.5rem"}}>
                <h2 style={{"margin": 0}}>Shopping list</h2>
                <div className="stat" style={{"fontSize": "1.2rem"}}>Total {money(w.total)}</div>
            </div>
            {<p className="empty">Add recipes to the week to build your shopping list.</p>
                if len(w.shopping) == 0
                else <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                                <th>For</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={l.id}>
                                    <td><strong>{l.name}</strong></td>
                                    <td className="num">{qty(l.quantity)} {l.unit}</td>
                                    <td className="num">{money(l.cost)}</td>
                                    <td className="muted small-text">{", ".join(l.recipes)}</td>
                                </tr>
                                for l in w.shopping
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td><strong>Total</strong></td>
                                <td></td>
                                <td className="num"><strong>{money(w.total)}</strong></td>
                                <td className="muted small-text">{meal_count} {"meal"
                                        if meal_count == 1
                                        else "meals"} planned</td>
                            </tr>
                        </tfoot>
                    </table>
                </div>}
        </div>
    </div>;
}
