impl page -> JsxPage {
    has entries: list[PlanEntryView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "0";
    has pick: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has add_error: str = "";
    has busy: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            entries = await week_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = f"Couldn't load your week: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        count = parseFloat(servings);
        if pick == "" {
            add_error = "Choose a recipe.";
            return;
        }
        if isNaN(count) or count <= 0 {
            add_error = "Servings must be more than 0.";
            return;
        }
        adding = True;
        add_error = "";
        try {
            out = await plan_meal(parseInt(day), pick, count);
            if out.ok {
                pick = "";
                await load();
            } else {
                add_error = out.error;
            }
        } except RemoteError as err {
            add_error = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def change(meal: PlanEntryView, step: float) {
        next = meal.servings + step;
        if next < 1 {
            return;
        }
        busy = meal.id;
        try {
            out = await update_meal(meal.id, next);
            if not out.ok {
                load_error = out.error;
            }
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't change it: {err.detail}";
        }
        busy = "";
    }

    async def take_off(meal: PlanEntryView) {
        busy = meal.id;
        try {
            await remove_meal(meal.id);
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't remove it: {err.detail}";
        }
        busy = "";
    }

    async def clear_all {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            await clear_week();
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't clear the week: {err.detail}";
        }
    }

    def add_on(d: int) {
        day = str(d);
        add_error = "";
        box = document.getElementById("plan-recipe");
        if box {
            box.focus();
        }
        window.scrollTo(0, 0);
    }

    total = sum([x.cost for x in entries]);
    portions = sum([x.servings for x in entries]);

    return <>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>{len(entries)} {"meal" if len(entries) == 1 else "meals"}, {amount(
                        portions
                    )} servings, about {money(total)} this week.</p>
            </div>
            <div className="row">
                <Link to="/shopping" className="button">Shopping list</Link>
                {<button className="danger" onClick={clear_all}>Clear week</button>
                    if len(entries) > 0
                    else None}
            </div>
        </div>
        <form
            className="card stack"
            onSubmit={add}
            aria-label="Add a meal"
            style={{"marginBottom": "1rem"}}
        >
            <div className="row" style={{"alignItems": "flex-end"}}>
                <label className="field" style={{"flex": "1 1 140px"}}>Day
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                        {[
                            <option key={n} value={str(n)}>{d}</option>
                            for (n, d) in enumerate(DAY_NAMES)
                        ]}
                    </select></label>
                <label className="field" style={{"flex": "3 1 220px"}}>Recipe
                    <select
                        id="plan-recipe"
                        value={pick}
                        onChange={lambda (e: any) {
                            pick = e.target.value;
                            add_error = "";
                        }}
                    >
                        <option value="">Choose a recipe…</option>
                        {[
                            <option key={r.id} value={r.id}>{r.name} · {money(
                                    r.cost_per_serving
                                )}/serving</option>
                            for r in recipes
                        ]}
                    </select></label>
                <label className="field" style={{"flex": "1 1 100px"}}>Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <button type="submit" disabled={adding}>
                    {"Adding…" if adding else "Add to plan"}
                </button>
            </div>
            {<div className="notice error" role="alert">{add_error}</div>
                if add_error != ""
                else None}
            {<p className="hint" style={{"margin": 0}}>No recipes yet. <Link
                    to="/recipes"
                >Create one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </form>
        <ErrorNote message={load_error} onRetry={load} />
        {<Loading label="Loading your week…" /> if loading and len(entries) == 0 else None}
        <div className="week">
            {[
                <section key={n} className="day" aria-label={d}>
                    <div className="day-head">
                        <h3>{d}</h3>
                        <button
                            className="icon-button small"
                            onClick={lambda { add_on(n); }}
                            aria-label={"Add a meal on " + d}
                        >+</button>
                    </div>
                    {[
                        <div key={x.id} className="meal">
                            <Link to={"/recipe/" + x.recipe_id}>{x.recipe_name}</Link>
                            <div className="muted small-text">{amount(x.servings)} {"serving"
                                    if x.servings == 1
                                    else "servings"} · {money(x.cost)}</div>
                            <div className="meal-controls">
                                <button
                                    className="icon-button small"
                                    disabled={busy == x.id or x.servings <= 1}
                                    onClick={lambda { change(x, -1.0) }}
                                    aria-label={"Fewer servings of " + x.recipe_name}
                                >−</button>
                                <button
                                    className="icon-button small"
                                    disabled={busy == x.id}
                                    onClick={lambda { change(x, 1.0) }}
                                    aria-label={"More servings of " + x.recipe_name}
                                >+</button>
                                <span className="small-text muted grow"></span>
                                <button
                                    className="icon-button small"
                                    disabled={busy == x.id}
                                    onClick={lambda { take_off(x) }}
                                    aria-label={"Remove " + x.recipe_name + " from " + d}
                                >✕</button>
                            </div>
                        </div>
                        for x in entries
                        if x.day == n
                    ]}
                    {<p className="muted small-text" style={{"margin": 0}}>Nothing planned.</p>
                        if len([x for x in entries if x.day == n]) == 0
                        else None}
                </section>
                for (n, d) in enumerate(DAY_NAMES)
            ]}
        </div>
    </>;
}
