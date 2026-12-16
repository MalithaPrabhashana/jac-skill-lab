impl page -> JsxPage {
    has meals: list[PlanItem] = [];
    has recipes: list[RecipeInfo] = [];
    has loading: bool = True;
    has failure: str = "";
    has day: str = "Monday";
    has recipe_id: str = "";
    has servings: str = "2";
    has note: str = "";
    has note_ok: bool = True;
    has busy: bool = False;
    has change_id: str = "";
    has change_to: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            meals = await get_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            failure = "Couldn't load your week: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        if recipe_id == "" {
            note = "Pick a recipe.";
            note_ok = False;
            return;
        }
        count = 0.0;
        try {
            count = float(servings.strip());
        } except ValueError {
            note = "Servings must be a number.";
            note_ok = False;
            return;
        }
        busy = True;
        try {
            res: Outcome = await plan_meal(day, recipe_id, count);
            note = res.message;
            note_ok = res.ok;
            if res.ok {
                meals = await get_plan();
            }
        } except RemoteError as err {
            note = "Couldn't add it: " + str(err.detail);
            note_ok = False;
        }
        busy = False;
    }

    async def drop(m: PlanItem) {
        try {
            res: Outcome = await remove_meal(m.id);
            note = res.message;
            note_ok = res.ok;
            meals = await get_plan();
        } except RemoteError as err {
            note = "Couldn't remove it: " + str(err.detail);
            note_ok = False;
        }
    }

    async def save_change(m: PlanItem) {
        count = 0.0;
        try {
            count = float(change_to.strip());
        } except ValueError {
            note = "Servings must be a number.";
            note_ok = False;
            return;
        }
        try {
            res: Outcome = await change_meal(m.id, count);
            note = res.message;
            note_ok = res.ok;
            if res.ok {
                change_id = "";
                meals = await get_plan();
            }
        } except RemoteError as err {
            note = "Couldn't change it: " + str(err.detail);
            note_ok = False;
        }
    }

    async def clear {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            res: Outcome = await clear_week();
            note = res.message;
            note_ok = res.ok;
            meals = await get_plan();
        } except RemoteError as err {
            note = "Couldn't clear it: " + str(err.detail);
            note_ok = False;
        }
    }

    def start_change(m: PlanItem) {
        change_id = m.id;
        change_to = amount(m.servings);
    }

    week_cost = sum([m.cost for m in meals]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    className="muted"
                >Put recipes on days. The shopping list adds up everything the week needs.</p>
            </div>
            <div className="row center">
                <span className="muted">{len(meals)} {"meal"
                        if len(meals) == 1
                        else "meals"} · {money(week_cost)}</span>
                <Link to="/shopping" className="btn primary">Shopping list →</Link>
            </div>
        </div>
        <form className="card plan-form" onSubmit={add} aria-label="Plan a meal">
            <div className="row">
                <label className="field">
                    <span>Day</span>
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                        {[<option key={d} value={d}>{d}</option> for d in DAYS]}
                    </select>
                </label>
                <label className="field grow">
                    <span>Recipe</span>
                    <select
                        value={recipe_id}
                        onChange={lambda (e: any) { recipe_id = e.target.value; }}
                    >
                        <option value="">Choose a recipe…</option>
                        {[
                            <option key={r.id} value={r.id}>{r.name} · {money(
                                    r.cost_per_serving
                                )}/serving</option>
                            for r in recipes
                        ]}
                    </select>
                </label>
                <label className="field qty-field">
                    <span>Servings</span>
                    <input
                        inputMode="decimal"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <button type="submit" className="btn primary" disabled={busy}>
                    {"Adding…" if busy else "Add to plan"}
                </button>
            </div>
            {<p className="muted small">You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </form>
        <Notice message={note} ok={note_ok} />
        {<Spinner label="Loading your week…" />
            if loading
            else (
                <ErrorNote message={failure} onRetry={load} />
                    if failure != ""
                    else <div className="week">
                        {[
                            <div key={d} className="day">
                                <h3>
                                    <span>{d}</span>
                                    <span className="muted small">
                                        {money(sum([m.cost for m in meals if m.day == d]))}
                                    </span>
                                </h3>
                                {[
                                    <div key={m.id} className="meal">
                                        <div>
                                            <Link to={"/recipe/" + m.recipe_id}>
                                                {m.recipe_name}
                                            </Link>
                                            <div className="muted small">{<span
                                                    className="row center"
                                                >
                                                    <input
                                                        className="qty-input"
                                                        aria-label={"Servings of " + m.recipe_name}
                                                        value={change_to}
                                                        onInput={lambda (e: any) { change_to = e.target.value; }}
                                                    />
                                                    <button
                                                        type="button"
                                                        className="btn small primary"
                                                        onClick={lambda { save_change(m) }}
                                                    >Save</button>
                                                </span>
                                                    if change_id == m.id
                                                    else <button
                                                        type="button"
                                                        className="linkish"
                                                        title="Change servings"
                                                        onClick={lambda { start_change(m); }}
                                                    >{amount(m.servings)} {"serving"
                                                            if m.servings == 1.0
                                                            else "servings"}</button>} · {money(
                                                    m.cost
                                                )}</div>
                                        </div>
                                        <button
                                            type="button"
                                            className="x"
                                            aria-label={"Remove " + m.recipe_name + " from " + d}
                                            title="Remove"
                                            onClick={lambda { drop(m) }}
                                        >✕</button>
                                    </div>
                                    for m in meals
                                    if m.day == d
                                ]}
                                {<p className="muted small empty-day">Nothing planned</p>
                                    if len([m for m in meals if m.day == d]) == 0
                                    else None}
                            </div>
                            for d in DAYS
                        ]}
                    </div>
            )}
        {<div className="row end">
            <button
                type="button"
                className="btn ghost danger"
                onClick={clear}
            >Clear the week</button>
        </div>
            if len(meals) > 0
            else None}
    </section>;
}
