impl page -> JsxPage {
    has entries: list[PlanEntry] = [];
    has recipes: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has flash: str = "";
    has pick: str = "";
    has day: str = "0";
    has servings: str = "2";
    has busy: bool = False;
    has form_error: str = "";
    has edit_id: str = "";
    has edit_text: str = "";
    has row_error: str = "";

    async def load {
        try {
            entries = await get_plan();
            recipes = await list_recipes();
            load_error = "";
        } except RemoteError as err {
            load_error = error_text(err, "load your week");
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        form_error = "";
        flash = "";
        if pick == "" {
            form_error = "Pick a recipe to plan.";
            return;
        }
        count = float(servings) if servings.strip() != "" else 0.0;
        if not (count > 0) {
            form_error = "Enter a number of servings greater than 0.";
            return;
        }
        busy = True;
        try {
            done = await plan_recipe(pick, int(day), count);
            if done.ok {
                flash = done.message;
                await load();
            } else {
                form_error = done.message;
            }
        } except RemoteError as err {
            form_error = error_text(err, "plan the meal");
        }
        busy = False;
    }

    async def save_servings(entry_id: str) {
        row_error = "";
        count = float(edit_text) if edit_text.strip() != "" else 0.0;
        try {
            done = await change_planned(entry_id, count);
            if done.ok {
                edit_id = "";
                await load();
            } else {
                row_error = done.message;
            }
        } except RemoteError as err {
            row_error = error_text(err, "save the servings");
        }
    }

    async def drop(entry_id: str) {
        row_error = "";
        flash = "";
        try {
            done = await unplan(entry_id);
            if done.ok {
                flash = done.message;
                await load();
            } else {
                row_error = done.message;
            }
        } except RemoteError as err {
            row_error = error_text(err, "take the meal off");
        }
    }

    async def clear_all {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            done = await clear_plan();
            flash = done.message;
            await load();
        } except RemoteError as err {
            row_error = error_text(err, "clear the week");
        }
    }

    def plan_on(n: int) {
        day = str(n);
        form_error = "";
        window.scrollTo({"top": 0, "behavior": "smooth"});
        box: any = document.getElementById("plan-recipe");
        if box is not None and box is not JsNull {
            box.focus();
        }
    }

    def start_edit(p: PlanEntry) {
        edit_id = p.id;
        edit_text = amount(p.servings);
        row_error = "";
    }

    week_total = sum([p.cost for p in entries]);

    if loading and len(entries) == 0 and len(recipes) == 0 {
        return <Loading text="Loading your week…" />;
    }

    return <div className="stack">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>Put recipes on days. The shopping list adds up everything the week needs.</p>
            </div>
            <div className="row">
                <div className="stat" style={{"marginRight": "1rem"}}>
                    <span className="value">{money(week_total)}</span>
                    <span className="label">this week</span>
                </div>
                <Link to="/shopping" className="button">Shopping list</Link>
            </div>
        </div>
        <Notice kind="error" text={load_error} retry={load} />
        {<div className="card empty">You have no recipes to plan yet. <Link
                to="/"
            >Create one</Link> or <Link to="/import">import one</Link> first.</div>
            if len(recipes) == 0 and load_error == ""
            else <form
                className="card row"
                onSubmit={add}
                aria-label="Plan a meal"
                style={{"alignItems": "flex-end"}}
            >
                <label style={{"flex": "2 1 220px"}}>Recipe
                    <select
                        id="plan-recipe"
                        value={pick}
                        onChange={lambda (e: any) { pick = e.target.value; }}
                    >
                        <option value="">Choose a recipe…</option>
                        {[<option key={c.id} value={c.id}>{c.name}</option> for c in recipes]}
                    </select></label>
                <label style={{"flex": "1 1 140px"}}>Day
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                        {[
                            <option key={str(n)} value={str(n)}>{d}</option>
                            for (n, d) in enumerate(DAYS)
                        ]}
                    </select></label>
                <label style={{"flex": "0 1 110px"}}>Servings
                    <input
                        type="number"
                        min="0"
                        step="any"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <button type="submit" disabled={busy}>
                    {"Adding…" if busy else "Add to plan"}
                </button>
                <div style={{"flexBasis": "100%"}}>
                    <Notice kind="error" text={form_error} />
                    <Notice kind="ok" text={flash} />
                </div>
            </form>}
        <Notice kind="error" text={row_error} />
        <div className="week">
            {[
                <section key={d} className="day" aria-label={d}>
                    <div>
                        <h3>{d}</h3>
                        <span className="small muted">
                            {money(sum([p.cost for p in entries if p.day == n]))}
                        </span>
                    </div>
                    {[
                        <div key={p.id} className="plan-item">
                            <div style={{"minWidth": "0"}}>
                                <Link to={"/recipe/" + p.recipe_id}>{p.recipe_name}</Link>
                                {<div
                                    className="row"
                                    style={{"flexWrap": "nowrap", "gap": "0.25rem", "marginTop": "0.25rem"}}
                                >
                                    <input
                                        type="number"
                                        min="0"
                                        step="any"
                                        aria-label={"Servings of " + p.recipe_name + " on " + d}
                                        value={edit_text}
                                        onInput={lambda (e: any) { edit_text = e.target.value; }}
                                        style={{"width": "4.5rem", "minHeight": "2rem", "padding": "0.2rem 0.4rem"}}
                                    />
                                    <button
                                        type="button"
                                        className="ghost"
                                        onClick={lambda { save_servings(p.id) }}
                                    >Save</button>
                                </div>
                                    if edit_id == p.id
                                    else <div className="small muted"><button
                                            type="button"
                                            className="linkish"
                                            aria-label={"Change servings of " + p.recipe_name + " on " + d}
                                            onClick={lambda { start_edit(p); }}
                                        >{amount(p.servings)} serving{""
                                                if p.servings == 1
                                                else "s"}</button> · {money(p.cost)}</div>}
                            </div>
                            <button
                                type="button"
                                className="ghost remove-x"
                                aria-label={"Take " + p.recipe_name + " off " + d}
                                onClick={lambda { drop(p.id) }}
                            >✕</button>
                        </div>
                        for p in entries
                        if p.day == n
                    ]}
                    {<span className="small muted">Nothing planned</span>
                        if len([p for p in entries if p.day == n]) == 0
                        else None}
                    <button
                        type="button"
                        className="ghost small"
                        style={{"marginTop": "auto", "alignSelf": "flex-start"}}
                        onClick={lambda { plan_on(n); }}
                        aria-label={"Plan a meal on " + d}
                    >+ Add</button>
                </section>
                for (n, d) in enumerate(DAYS)
            ]}
        </div>
        {<div className="row">
            <button type="button" className="danger" onClick={clear_all}>Clear the week</button>
        </div>
            if len(entries) > 0
            else None}
    </div>;
}
