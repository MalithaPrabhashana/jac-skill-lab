impl page -> JsxPage {
    has entries: list[PlanEntry] = [];
    has recipes: list[Choice] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "0";
    has recipe: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has form_error: str = "";
    has drafts: dict[str, str] = {};

    async def load {
        loading = True;
        load_error = "";
        try {
            entries = await list_plan();
            recipes = await recipe_choices();
            drafts = {};
        } except RemoteError as err {
            load_error = "Couldn't load your week plan: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        form_error = "";
        if recipe == "" {
            form_error = "Pick a recipe.";
            return;
        }
        count = 0.0;
        try {
            count = float(servings.strip());
        } except Exception {
            form_error = "Servings must be a number.";
            return;
        }
        adding = True;
        try {
            res: Outcome = await add_to_plan(int(day), recipe, count);
            if res.ok {
                await load();
            } else {
                form_error = res.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't add it: " + str(err.detail);
        }
        adding = False;
    }

    async def save_servings(en: PlanEntry) {
        text = drafts.get(en.id, "");
        if text == "" {
            return;
        }
        value = 0.0;
        try {
            value = float(text.strip());
        } except Exception {
            load_error = "Servings must be a number.";
            return;
        }
        if value == en.servings {
            return;
        }
        try {
            res: Outcome = await set_plan_servings(en.id, value);
            if res.ok {
                await load();
            } else {
                load_error = res.error;
            }
        } except RemoteError as err {
            load_error = "Couldn't save the servings: " + str(err.detail);
        }
    }

    async def take_out(en: PlanEntry) {
        try {
            res: Outcome = await remove_from_plan(en.id);
            if res.ok {
                await load();
            } else {
                load_error = res.error;
            }
        } except RemoteError as err {
            load_error = "Couldn't remove it: " + str(err.detail);
        }
    }

    async def clear_all {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            await clear_plan();
            await load();
        } except RemoteError as err {
            load_error = "Couldn't clear the plan: " + str(err.detail);
        }
    }

    def set_draft(en: PlanEntry, v: str) {
        copy = dict(drafts);
        copy[en.id] = v;
        drafts = copy;
    }

    week_total = sum([en.cost for en in entries]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    className="muted"
                >Put recipes on days with the servings you need. The shopping list follows the plan.</p>
            </div>
            <div className="row-actions">
                <span className="strong">Week: {money(week_total)}</span>
                <Link to="/shopping" className="btn btn-primary">Shopping list →</Link>
            </div>
        </div>
        <form className="card" onSubmit={add}>
            <div className="row" style={{"alignItems": "flex-end"}}>
                <label className="field" style={{"flex": "2 1 220px"}}>
                    <span>Recipe</span>
                    <select
                        name="recipe"
                        value={recipe}
                        onChange={lambda (e: any) { recipe = e.target.value; }}
                    >
                        <option value="">Choose a recipe…</option>
                        {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                    </select>
                </label>
                <label className="field">
                    <span>Day</span>
                    <select
                        name="day"
                        value={day}
                        onChange={lambda (e: any) { day = e.target.value; }}
                    >
                        {[
                            <option key={str(n)} value={str(n)}>{d}</option>
                            for (n, d) in enumerate(DAY_NAMES)
                        ]}
                    </select>
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        name="servings"
                        inputMode="decimal"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <div style={{"flex": "0 0 auto"}}>
                    <button className="btn btn-primary" type="submit" disabled={adding}>
                        {"Adding…" if adding else "Add to plan"}
                    </button>
                </div>
            </div>
            {<div
                className="alert alert-error"
                role="alert"
                style={{"marginTop": "0.75rem", "marginBottom": "0"}}
            >{form_error}</div>
                if form_error != ""
                else None}
            {<p className="hint" style={{"marginTop": "0.5rem"}}>You have no recipes yet: <Link
                    to="/recipes"
                >make one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </form>
        {<div style={{"marginTop": "1rem"}}><ErrorBox message={load_error} retry={load} /></div>
            if load_error != ""
            else None}
        {<Spinner />
            if loading and len(entries) == 0
            else <div className="week" style={{"marginTop": "1rem"}}>
                {[
                    <div key={str(n)} className="day" data-day={d}>
                        <h3>{d}</h3>
                        {[
                            <div key={en.id} className="day-item">
                                <div className="day-item-top">
                                    <Link to={"/recipe/" + en.recipe_id}>{en.recipe_name}</Link>
                                    <button
                                        className="x-btn"
                                        aria-label={"Remove " + en.recipe_name + " from " + d}
                                        onClick={lambda { take_out(en) }}
                                    >✕</button>
                                </div>
                                <div className="row-actions small">
                                    <input
                                        className="serv-input"
                                        aria-label="Servings"
                                        inputMode="decimal"
                                        value={drafts.get(en.id, qty(en.servings))}
                                        onInput={lambda (e: any) { set_draft(en, e.target.value); }}
                                        onBlur={lambda { save_servings(en) }}
                                        onKeyDown={lambda (e: any) {
                                            if e.key == "Enter" {
                                                e.target.blur();
                                            }
                                        }}
                                    />
                                    <span className="muted">servings · {money(en.cost)}</span>
                                </div>
                            </div>
                            for en in entries
                            if en.day == n
                        ]}
                        {<p className="muted small">Nothing planned.</p>
                            if len([x for x in entries if x.day == n]) == 0
                            else None}
                    </div>
                    for (n, d) in enumerate(DAY_NAMES)
                ]}
            </div>}
        {<div className="row-actions" style={{"marginTop": "1rem"}}>
            <button
                className="btn btn-danger-ghost btn-sm"
                onClick={clear_all}
            >Clear the week</button>
        </div>
            if len(entries) > 0
            else None}
    </section>;
}
