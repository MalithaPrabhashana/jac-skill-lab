impl page -> JsxPage {
    has plan: list[PlanView] = [];
    has recipes: list[RecipeSummary] = [];
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";
    has action_problem: str = "";
    has picks: dict[str, str] = {};
    has counts: dict[str, str] = {};
    has busy: bool = False;

    async def refresh_list {
        shop = await shopping_list();
    }

    async def load {
        loading = True;
        problem = "";
        try {
            plan = await get_plan();
            recipes = await list_recipes();
            await refresh_list();
        } except RemoteError as err {
            problem = "Couldn't load your week: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(day: str) {
        action_problem = "";
        rid = picks.get(day, "");
        if rid == "" {
            action_problem = "Pick a recipe for " + day + ".";
            return;
        }
        count = 0;
        try {
            count = int(counts.get(day, "2").strip());
        } except Exception {
            action_problem = "Servings must be a whole number.";
            return;
        }
        busy = True;
        try {
            plan = await add_to_plan(day, rid, count);
            picks = {**picks, day: ""};
            await refresh_list();
        } except RemoteError as err {
            action_problem = err.detail;
        }
        busy = False;
    }

    async def change(meal: PlanView, text: str) {
        action_problem = "";
        count = 0;
        try {
            count = int(text.strip());
        } except Exception {
            return;
        }
        if count == meal.servings {
            return;
        }
        try {
            plan = await set_plan_servings(meal.id, count);
            await refresh_list();
        } except RemoteError as err {
            action_problem = err.detail;
        }
    }

    async def drop(meal: PlanView) {
        action_problem = "";
        try {
            plan = await remove_from_plan(meal.id);
            await refresh_list();
        } except RemoteError as err {
            action_problem = err.detail;
        }
    }

    async def clear_week {
        if not window.confirm("Remove every meal from this week?") {
            return;
        }
        try {
            plan = await clear_plan();
            await refresh_list();
        } except RemoteError as err {
            action_problem = err.detail;
        }
    }

    week_cost = 0.0;
    for m in plan {
        week_cost = week_cost + m.cost;
    }

    return <div className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    className="muted"
                >Put recipes on days; the shopping list adds up everything the week needs.</p>
            </div>
            <div className="row no-print">
                <button
                    className="btn ghost"
                    onClick={lambda { window.print(); }}
                >Print list</button>
                {<button className="btn danger" onClick={clear_week}>Clear week</button>
                    if len(plan) > 0
                    else None}
            </div>
        </div>
        <ErrorBox message={problem} onRetry={load} />
        <ErrorBox message={action_problem} />
        {<Spinner label="Loading your week…" />
            if loading and len(plan) == 0 and len(recipes) == 0
            else None}
        {<div className="notice warn">You have no recipes yet. <Link
                to="/"
            >Create one</Link> to plan your week.</div>
            if not loading and len(recipes) == 0 and problem == ""
            else None}
        <div className="week no-print">
            {[
                <section key={day} className="card day stack">
                    <h3>{day}</h3>
                    <ul className="list">
                        {[
                            <li key={m.id} className="list-row">
                                <div className="grow">
                                    <div className="title">
                                        <Link to={"/recipe/" + m.recipe_id}>{m.recipe_name}</Link>
                                    </div>
                                    <div className="muted small">{money(m.cost)}</div>
                                </div>
                                <input
                                    style={{"width": "3.5rem"}}
                                    aria-label={"Servings of " + m.recipe_name + " on " + day}
                                    inputMode="numeric"
                                    defaultValue={str(m.servings)}
                                    onBlur={lambda (e: any) { change(m, e.target.value) }}
                                />
                                <button
                                    className="btn ghost small"
                                    aria-label={"Remove " + m.recipe_name + " from " + day}
                                    onClick={lambda { drop(m) }}
                                >✕</button>
                            </li>
                            for m in plan
                            if m.day == day
                        ]}
                    </ul>
                    <div className="row">
                        <select
                            aria-label={"Recipe for " + day}
                            style={{"flex": "1"}}
                            value={picks.get(day, "")}
                            onChange={lambda (e: any) { picks = {**picks, day: e.target.value}; }}
                        >
                            <option value="">Add a recipe…</option>
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                        </select>
                        <input
                            style={{"width": "3.5rem"}}
                            aria-label={"Servings for " + day}
                            inputMode="numeric"
                            value={counts.get(day, "2")}
                            onInput={lambda (e: any) { counts = {**counts, day: e.target.value}; }}
                        />
                        <button
                            className="btn small primary"
                            disabled={busy}
                            onClick={lambda { add(day) }}
                        >Add</button>
                    </div>
                </section>
                for day in DAYS
            ]}
        </div>
        <section className="card" style={{"marginTop": "1.25rem"}}>
            <div className="row spread">
                <h2>Shopping list</h2>
                <span className="muted small">{len(plan)} meals · {money(
                        week_cost
                    )} for the week</span>
            </div>
            {<p className="empty">Your shopping list is empty. Add recipes to days above.</p>
                if shop is not None and len(shop.items) == 0
                else None}
            {<table className="table">
                <thead>
                    <tr>
                        <th>Ingredient</th>
                        <th className="num">Quantity</th>
                        <th>For</th>
                        <th className="num">Cost</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={it.id}>
                            <td>{it.name}</td>
                            <td className="num">{qty_text(it.qty)} {it.unit}</td>
                            <td className="muted small">{", ".join(it.recipes)}</td>
                            <td className="num">{money(it.cost)}</td>
                        </tr>
                        for it in (shop.items if shop is not None else [])
                    ]}
                </tbody>
                <tfoot>
                    <tr>
                        <td colSpan={3}>Total</td>
                        <td className="num">{money(shop.total if shop is not None else 0.0)}</td>
                    </tr>
                </tfoot>
            </table>
                if shop is not None and len(shop.items) > 0
                else None}
        </section>
    </div>;
}
