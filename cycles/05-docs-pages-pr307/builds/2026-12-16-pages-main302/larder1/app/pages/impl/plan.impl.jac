impl page -> JsxPage {
    has items: list[PlanItem] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has pick: str = "";
    has day: str = "0";
    has servings: str = "2";
    has form_error: str = "";
    has adding: bool = False;
    has notice: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_plan();
            recipes = await list_recipes();
        } except RemoteError as problem {
            load_error = "Couldn't load your week: " + problem.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        form_error = "";
        notice = "";
        if pick == "" {
            form_error = "Pick a recipe.";
            return;
        }
        count = parseFloat(servings);
        if isNaN(count) or count <= 0 {
            form_error = "Enter a number of servings more than zero.";
            return;
        }
        adding = True;
        try {
            done: Outcome = await add_to_plan(parseInt(day), pick, count);
            if done.ok {
                await load();
            } else {
                form_error = done.error;
            }
        } except RemoteError as problem {
            form_error = "Couldn't add it: " + problem.detail;
        }
        adding = False;
    }

    async def change(it: PlanItem, delta: float) {
        next = it.servings + delta;
        if next <= 0 {
            return;
        }
        try {
            done: Outcome = await set_plan_servings(it.id, next);
            if not done.ok {
                notice = done.error;
            }
            await load();
        } except RemoteError as problem {
            notice = "Couldn't change it: " + problem.detail;
        }
    }

    async def drop(it: PlanItem) {
        try {
            await remove_from_plan(it.id);
            await load();
        } except RemoteError as problem {
            notice = "Couldn't remove it: " + problem.detail;
        }
    }

    async def clear_week {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            await clear_plan();
            await load();
        } except RemoteError as problem {
            notice = "Couldn't clear the week: " + problem.detail;
        }
    }

    def plan_day(d: int) {
        day = str(d);
        document.getElementById("plan-recipe").focus();
    }

    week_cost = sum([it.cost for it in items]);

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="muted">
                    {str(len(items))
                        + (" meal" if len(items) == 1 else " meals")
                        + " planned · "
                        + money(week_cost)
                        + " for the week"
                        if len(items) > 0
                        else "Put recipes on the days you'll cook them."}
                </p>
            </div>
            <div className="actions">
                <Link to="/shopping" className="btn btn-primary">🛒 Shopping list</Link>
                {<button
                    type="button"
                    className="btn btn-ghost danger"
                    onClick={clear_week}
                >Clear week</button>
                    if len(items) > 0
                    else None}
            </div>
        </header>
        <ErrorNote message={load_error} onRetry={load} />
        {<p className="notice" role="status">{notice}</p> if notice != "" else None}
        <section className="card">
            {<p className="muted">You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> or <Link to="/import">import one</Link> first.</p>
                if not loading and len(recipes) == 0
                else <form className="plan-form" onSubmit={add}>
                    <label className="field">
                        <span>Recipe</span>
                        <select
                            id="plan-recipe"
                            value={pick}
                            onChange={lambda (e: any) { pick = e.target.value; }}
                        >
                            <option value="">Choose a recipe…</option>
                            {[
                                <option key={r.id} value={r.id}>{r.name} ({money(
                                        r.cost_per_serving
                                    )} / serving)</option>
                                for r in recipes
                            ]}
                        </select>
                    </label>
                    <label className="field">
                        <span>Day</span>
                        <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                            {[
                                <option key={d} value={str(i)}>{d}</option>
                                for (i, d) in enumerate(DAYS)
                            ]}
                        </select>
                    </label>
                    <label className="field">
                        <span>Servings</span>
                        <input
                            inputMode="decimal"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                    <button type="submit" className="btn btn-primary" disabled={adding}>
                        {"Adding…" if adding else "Add to week"}
                    </button>
                </form>}
            {<p className="form-error" role="alert" style={{"marginTop": "10px"}}>{form_error}</p>
                if form_error != ""
                else None}
        </section>
        {<Spinner label="Loading your week…" /> if loading and len(items) == 0 else None}
        <div className="week">
            {[
                <section key={d} className="day" aria-label={d}>
                    <h3>{d}</h3>
                    {[
                        <div key={it.id} className="meal">
                            <Link to={"/recipe/" + it.recipe_id} className="meal-name">
                                {it.recipe_name}
                            </Link>
                            <div className="meal-foot">
                                <span className="stepper">
                                    <button
                                        type="button"
                                        className="icon-btn"
                                        aria-label={"One serving fewer of " + it.recipe_name}
                                        onClick={lambda { change(it, -1.0) }}
                                        disabled={it.servings <= 1}
                                    >−</button>
                                    {trim_number(it.servings)}
                                    <button
                                        type="button"
                                        className="icon-btn"
                                        aria-label={"One serving more of " + it.recipe_name}
                                        onClick={lambda { change(it, 1.0) }}
                                    >+</button>
                                </span>
                                <span>{money(it.cost)}</span>
                                <button
                                    type="button"
                                    className="icon-btn"
                                    aria-label={"Remove " + it.recipe_name + " from " + d}
                                    onClick={lambda { drop(it) }}
                                >✕</button>
                            </div>
                        </div>
                        for it in items
                        if it.day == i
                    ]}
                    <button
                        type="button"
                        className="btn btn-ghost btn-small"
                        onClick={lambda { plan_day(i); }}
                        aria-label={"Plan a meal on " + d}
                    >+ Add</button>
                </section>
                for (i, d) in enumerate(DAYS)
            ]}
        </div>
    </div>;
}
