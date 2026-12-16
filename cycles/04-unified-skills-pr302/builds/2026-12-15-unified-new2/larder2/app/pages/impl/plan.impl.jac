impl page -> JsxPage {
    has entries: list[PlanEntryView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has day: str = "Monday";
    has recipe_id: str = "";
    has servings: str = "2";
    has form_error: str = "";
    has adding: bool = False;

    async def load {
        loading = True;
        problem = "";
        try {
            entries = await week_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = "Couldn't load your plan: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        form_error = "";
        q = parseFloat(servings);
        if recipe_id == "" {
            form_error = "Pick a recipe.";
            return;
        }
        if isNaN(q) or q <= 0 {
            form_error = "Servings must be more than 0.";
            return;
        }
        adding = True;
        try {
            out: Outcome = await add_to_plan(day, recipe_id, float(q));
            if out.ok {
                await load();
            } else {
                form_error = out.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't add it: " + err.detail;
        }
        adding = False;
    }

    async def change(p: PlanEntryView, value: str) {
        q = parseFloat(value);
        if isNaN(q) or q <= 0 {
            return;
        }
        try {
            out: Outcome = await update_plan_entry(p.id, float(q));
            if out.ok {
                entries = await week_plan();
            } else {
                problem = out.error;
            }
        } except RemoteError as err {
            problem = "Couldn't change it: " + err.detail;
        }
    }

    async def drop(p: PlanEntryView) {
        try {
            await remove_from_plan(p.id);
            entries = await week_plan();
        } except RemoteError as err {
            problem = "Couldn't remove it: " + err.detail;
        }
    }

    async def clear {
        if not window.confirm("Clear the whole week?") {
            return;
        }
        try {
            await clear_plan();
            await load();
        } except RemoteError as err {
            problem = "Couldn't clear it: " + err.detail;
        }
    }

    week_cost = sum([p.cost for p in entries]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="muted">{len(entries)} dish{""
                        if len(entries) == 1
                        else "es"} planned · {money(week_cost)} for the week
                </p>
            </div>
            <div className="row tight">
                <Link to="/shopping" className="button-link">Shopping list →</Link>
                {<button className="ghost danger" onClick={clear}>Clear week</button>
                    if len(entries) > 0
                    else None}
            </div>
        </div>
        <form className="card" onSubmit={add}>
            <div className="row">
                <label className="field narrow">
                    <span>Day</span>
                    <select
                        name="plan-day"
                        value={day}
                        onChange={lambda (e: any) { day = e.target.value; }}
                    >{[<option key={d} value={d}>{d}</option> for d in DAYS]}</select>
                </label>
                <label className="field">
                    <span>Recipe</span>
                    <select
                        name="plan-recipe"
                        value={recipe_id}
                        onChange={lambda (e: any) { recipe_id = e.target.value; }}
                    >
                        <option value="">Choose…</option>
                        {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                    </select>
                </label>
                <label className="field narrow">
                    <span>Servings</span>
                    <input
                        name="plan-servings"
                        inputMode="decimal"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <button type="submit" className="primary" disabled={adding}>
                    {"Adding…" if adding else "Add to week"}
                </button>
            </div>
            {<p className="error" role="alert">{form_error}</p> if form_error != "" else None}
            {<p className="muted small">You have no recipes yet. <Link
                    to="/"
                >Create one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </form>
        <Problem text={problem} retry={load} />
        {<Spinner label="Loading your week…" /> if loading else None}
        <div className="week">
            {[
                <div key={d} className="card day">
                    <h3>{d}</h3>
                    {<p className="muted small">Nothing planned.</p>
                        if len([p for p in entries if p.day == d]) == 0
                        else None}
                    <ul className="plan-list">
                        {[
                            <li key={p.id} className="plan-item">
                                <Link to={"/recipe/" + p.recipe_id} className="title-link">
                                    {p.recipe_name}
                                </Link>
                                <div className="row tight plan-controls">
                                    <input
                                        className="servings-input"
                                        aria-label={"Servings of " + p.recipe_name}
                                        inputMode="decimal"
                                        defaultValue={amount(p.servings)}
                                        onBlur={lambda (e: any) { change(p, e.target.value) }}
                                    />
                                    <span className="muted small">serv. · {money(p.cost)}</span>
                                    <button
                                        className="ghost small danger"
                                        aria-label={"Remove " + p.recipe_name}
                                        onClick={lambda { drop(p) }}
                                    >✕</button>
                                </div>
                            </li>
                            for p in entries
                            if p.day == d
                        ]}
                    </ul>
                </div>
                for d in DAYS
            ]}
        </div>
    </section>;
}
