impl page -> JsxPage {
    has plan: WeekPlan | None = None;
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "0";
    has recipe: str = "";
    has servings: str = "2";
    has busy: bool = False;
    has form_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            plan = await get_week();
            recipes = await list_recipes();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        count = parseFloat(servings);
        if recipe == "" {
            form_error = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count <= 0 {
            form_error = "Enter a number of servings more than 0.";
            return;
        }
        busy = True;
        form_error = "";
        try {
            plan = await plan_meal(parseInt(day), recipe, count);
        } except RemoteError as err {
            form_error = err.detail;
        }
        busy = False;
    }

    async def remove(p: PlanEntry) {
        try {
            plan = await unplan_meal(p.id);
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    async def clear {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            plan = await clear_week();
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    entries = plan.entries if plan is not None else [];

    return <div className="page">
        <div className="page-head">
            <div className="row between">
                <h1>Week plan</h1>
                <div className="actions">
                    <Link to="/shopping" className="btn primary small">Shopping list</Link>
                    {<button className="btn ghost small danger" onClick={clear}>Clear week</button>
                        if len(entries) > 0
                        else None}
                </div>
            </div>
            <p className="muted">
                {f"{len(entries)} meal(s) planned, costing {money(plan.total_cost)} in all."
                    if plan is not None
                    else "Put recipes on the days you'll cook them."}
            </p>
        </div>
        <form className="card row" onSubmit={add}>
            <label className="field">
                <span>Day</span>
                <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                    {[<option key={d} value={str(i)}>{d}</option> for (i, d) in enumerate(DAYS)]}
                </select>
            </label>
            <label className="field grow">
                <span>Recipe</span>
                <select value={recipe} onChange={lambda (e: any) { recipe = e.target.value; }}>
                    <option value="">Choose…</option>
                    {[
                        <option key={r.id} value={r.id}>
                            {f"{r.name} ({money(r.cost_per_serving)} a serving)"}
                        </option>
                        for r in recipes
                    ]}
                </select>
            </label>
            <label className="field">
                <span>Servings</span>
                <input
                    className="num"
                    type="number"
                    min="0"
                    step="any"
                    value={servings}
                    onInput={lambda (e: any) { servings = e.target.value; }}
                />
            </label>
            <button className="btn primary" type="submit" disabled={busy}>
                {"Adding…" if busy else "Add to week"}
            </button>
            {<div className="error" role="alert" style={{"flexBasis": "100%"}}>{form_error}</div>
                if form_error != ""
                else None}
            {<p className="hint" style={{"flexBasis": "100%"}}>You have no recipes yet: <Link
                    to="/recipes"
                >make one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </form>
        {<Spinner /> if loading and plan is None else None}
        <ErrorBox message={load_error} onRetry={load} />
        <div className="days">
            {[
                <section key={d} className="card day">
                    <h3>{d}</h3>
                    {[
                        <div key={p.id} className="meal">
                            <div>
                                <Link to={f"/recipe/{p.recipe_id}"}>{p.recipe_name}</Link>
                                <div className="muted small">{qty(p.servings)} serving{""
                                        if p.servings == 1.0
                                        else "s"} · {money(p.cost)}</div>
                            </div>
                            <button
                                className="x"
                                title={f"Take {p.recipe_name} off {d}"}
                                aria-label={f"Take {p.recipe_name} off {d}"}
                                onClick={lambda { remove(p) }}
                            >×</button>
                        </div>
                        for p in entries
                        if p.day == i
                    ]}
                    {<div className="muted small">Nothing planned</div>
                        if len([p for p in entries if p.day == i]) == 0
                        else None}
                </section>
                for (i, d) in enumerate(DAYS)
            ]}
        </div>
    </div>;
}
