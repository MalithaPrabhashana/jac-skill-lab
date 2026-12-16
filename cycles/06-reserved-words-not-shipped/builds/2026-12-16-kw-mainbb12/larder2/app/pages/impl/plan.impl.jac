impl page -> JsxPage {
    has entries: list[PlanEntryView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has day: str = "Mon";
    has recipe_id: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has form_error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            entries = await get_plan();
            recipes = await list_recipes();
        } except RemoteError as e {
            error = "Couldn't load your week: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        n = int(servings) if servings.strip().isdigit() else 0;
        if recipe_id == "" {
            form_error = "Choose a recipe.";
            return;
        }
        if n < 1 {
            form_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        adding = True;
        form_error = "";
        try {
            entries = await add_to_plan(day, recipe_id, n);
        } except RemoteError as err {
            form_error = err.detail;
        }
        adding = False;
    }

    async def change(id: str, n: int) {
        if n < 1 {
            return;
        }
        try {
            entries = await set_plan_servings(id, n);
        } except RemoteError as err {
            error = "Couldn't change it: " + err.detail;
        }
    }

    async def drop(id: str) {
        try {
            entries = await remove_from_plan(id);
        } except RemoteError as err {
            error = "Couldn't remove it: " + err.detail;
        }
    }

    async def clear {
        if not window.confirm("Clear the whole week?") {
            return;
        }
        try {
            entries = await clear_plan();
        } except RemoteError as err {
            error = "Couldn't clear it: " + err.detail;
        }
    }

    week_cost = sum([x.cost for x in entries]);

    return <section>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>{f"{len(entries)} meal(s) planned · {money(week_cost)} for the week"}</p>
            </div>
            <div className="row">
                <Link to="/shopping">
                    <button className="primary" tabIndex={-1}>Shopping list</button>
                </Link>
                {<button className="danger" onClick={clear}>Clear week</button>
                    if len(entries) > 0
                    else None}
            </div>
        </div>
        <div className="card">
            <h2>Add to the week</h2>
            {<p className="muted small">You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> or <Link to="/import">import one</Link> first.</p>
                if not loading and len(recipes) == 0
                else <form onSubmit={add} className="row" style={{"alignItems": "flex-end"}}>
                    <label className="field" style={{"flex": "1 1 120px"}}>
                    Day
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                            {[<option key={d} value={d}>{DAY_NAMES[d]}</option> for d in WEEK]}
                        </select></label>
                    <label className="field" style={{"flex": "3 1 200px"}}>
                    Recipe
                    <select
                            value={recipe_id}
                            onChange={lambda (e: any) { recipe_id = e.target.value; }}
                        >
                            <option value="">Choose…</option>
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                        </select></label>
                    <label className="field" style={{"flex": "0 1 100px"}}>
                    Servings
                    <input
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <button type="submit" className="primary" disabled={adding}>
                        {"Adding…" if adding else "Add"}
                    </button>
                </form>}
            {<div className="notice error" role="alert" style={{"marginTop": "0.75rem"}}>
                {form_error}
            </div>
                if form_error != ""
                else None}
        </div>
        <div style={{"marginTop": "1rem"}}>
            <ErrorNote message={error} onRetry={load} />
            {<Loading />
                if loading
                else <div className="week">
                    {[
                        <div className="card day" key={d}>
                            <h3>
                                <span>{DAY_NAMES[d]}</span>
                                <span className="muted small">
                                    {money(sum([x.cost for x in entries if x.day == d]))}
                                </span>
                            </h3>
                            {[
                                <div className="chip" key={x.id}>
                                    <div style={{"minWidth": "0"}}>
                                        <Link to={"/recipe/" + x.recipe_id}>{x.recipe_name}</Link>
                                        <div className="row small muted" style={{"gap": "0.25rem"}}>
                                            <button
                                                className="link icon"
                                                aria-label={"Fewer servings of " + x.recipe_name}
                                                disabled={x.servings <= 1}
                                                onClick={lambda { change(x.id, x.servings - 1) }}
                                            >−</button>
                                            <span>
                                                {f"{x.servings} serving"
                                                    + ("" if x.servings == 1 else "s")}
                                            </span>
                                            <button
                                                className="link icon"
                                                aria-label={"More servings of " + x.recipe_name}
                                                onClick={lambda { change(x.id, x.servings + 1) }}
                                            >+</button>
                                        </div>
                                    </div>
                                    <button
                                        className="link danger"
                                        aria-label={"Remove " + x.recipe_name + " from " + DAY_NAMES[d]}
                                        onClick={lambda { drop(x.id) }}
                                    >✕</button>
                                </div>
                                for x in entries
                                if x.day == d
                            ]}
                            {<p className="muted small" style={{"margin": "0"}}>Nothing planned.</p>
                                if len([x for x in entries if x.day == d]) == 0
                                else None}
                        </div>
                        for d in WEEK
                    ]}
                </div>}
        </div>
    </section>;
}
