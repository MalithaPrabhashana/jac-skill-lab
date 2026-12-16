impl money(x: float) -> str {
    return f"{x:,.2f}";
}

impl amount(x: float) -> str {
    return f"{x:.2f}".rstrip("0").rstrip(".");
}

impl page -> JsxPage {
    has entries: list[PlanEntry] = [];
    has recs: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has error: str = "";
    has add_day: int = -1;
    has pick: str = "";
    has servings: str = "2";
    has busy: bool = False;
    has edit_id: str = "";
    has edit_val: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            entries = await get_plan();
            recs = await list_recipes();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def open_add(day: int) {
        add_day = day;
        pick = "";
        servings = "2";
        error = "";
    }

    async def add(e: any) {
        e.preventDefault();
        error = "";
        if pick == "" {
            error = "Choose a recipe.";
            return;
        }
        count = 0.0;
        try {
            count = float(servings.strip());
        } except ValueError {
            error = "Servings is a number, such as 2.";
            return;
        }
        busy = True;
        try {
            entries = await plan_recipe(add_day, pick, count);
            add_day = -1;
        } except RemoteError as err {
            error = err.detail;
        }
        busy = False;
    }

    async def save_servings(slot: PlanEntry) {
        error = "";
        count = 0.0;
        try {
            count = float(edit_val.strip());
        } except ValueError {
            error = "Servings is a number, such as 2.";
            return;
        }
        try {
            entries = await set_planned_servings(slot.id, count);
            edit_id = "";
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def drop(slot: PlanEntry) {
        error = "";
        try {
            entries = await unplan(slot.id);
        } except RemoteError as err {
            error = err.detail;
        }
    }

    async def clear_all {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            entries = await clear_plan();
        } except RemoteError as err {
            error = err.detail;
        }
    }

    week_cost = sum([x.cost for x in entries]);
    if loading and len(entries) == 0 and len(recs) == 0 {
        return <section className="page">
            <h1>Week plan</h1>
            <p className="muted">Loading your week…</p>
        </section>;
    }
    if load_error != "" {
        return <section className="page">
            <h1>Week plan</h1>
            <div className="alert error" role="alert">
                <span>{load_error}</span>
                <button className="small" onClick={load}>Retry</button>
            </div>
        </section>;
    }
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="muted">
                    {f"{len(entries)} meal"
                        + ("" if len(entries) == 1 else "s")
                        + f" planned · {money(week_cost)} for the week"}
                </p>
            </div>
            <div className="actions">
                {<button className="ghost danger" onClick={clear_all}>Clear week</button>
                    if len(entries) > 0
                    else None}
                <Link to="/shopping" className="btn-link">Shopping list →</Link>
            </div>
        </div>
        {<div className="alert warn" role="status">
            <span>You have no recipes yet. <Link to="/">Create one</Link> or <Link
                    to="/import"
                >import one</Link> to plan your week.</span>
        </div>
            if len(recs) == 0
            else None}
        {<p className="alert error" role="alert">{error}</p>
            if error != "" and add_day == -1
            else None}
        <div className="week">
            {[
                <div key={day_name} className="day card">
                    <div className="day-head">
                        <h2>{day_name}</h2>
                        <span className="muted small">
                            {money(sum([x.cost for x in entries if x.day == n]))}
                        </span>
                    </div>
                    <ul className="list meals">
                        {[
                            <li key={m.id} className="meal">
                                <Link to={"/recipe/" + m.recipe_id} className="meal-name">
                                    {m.recipe_name}
                                </Link>
                                <div className="meal-meta">
                                    {<span className="qty-edit">
                                        <input
                                            aria-label={"Servings of " + m.recipe_name}
                                            inputMode="decimal"
                                            value={edit_val}
                                            onInput={lambda (e: any) { edit_val = e.target.value; }}
                                        />
                                        <button
                                            className="small primary"
                                            onClick={lambda { save_servings(m) }}
                                        >Save</button>
                                    </span>
                                        if edit_id == m.id
                                        else (<button
                                            className="qty ghost small"
                                            title="Change the servings"
                                            onClick={lambda {
                                                edit_id = m.id;
                                                edit_val = amount(m.servings);
                                            }}
                                        >
                                            {amount(m.servings)
                                                + " serving"
                                                + ("" if m.servings == 1.0 else "s")}
                                        </button>)}
                                    <span className="muted small">{money(m.cost)}</span>
                                    <button
                                        className="ghost small danger"
                                        aria-label={"Remove " + m.recipe_name + " from " + day_name}
                                        onClick={lambda { drop(m) }}
                                    >✕</button>
                                </div>
                            </li>
                            for m in entries
                            if m.day == n
                        ]}
                    </ul>
                    {<form
                        className="stack plan-add"
                        onSubmit={add}
                        aria-label={"Add a meal to " + day_name}
                    >
                        <select
                            aria-label="Recipe"
                            value={pick}
                            onChange={lambda (e: any) { pick = e.target.value; }}
                        >
                            <option value="">Choose a recipe…</option>
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in recs]}
                        </select>
                        <div className="add-row plan-row">
                            <input
                                aria-label="Servings"
                                inputMode="decimal"
                                value={servings}
                                onInput={lambda (e: any) { servings = e.target.value; }}
                            />
                            <button
                                className="primary small"
                                type="submit"
                                disabled={busy}
                            >Add</button>
                            <button
                                className="ghost small"
                                type="button"
                                onClick={lambda { add_day = -1; }}
                            >Cancel</button>
                        </div>
                        {<p className="alert error" role="alert">{error}</p>
                            if error != ""
                            else None}
                    </form>
                        if add_day == n
                        else (<button
                            className="ghost small add-meal"
                            onClick={lambda { open_add(n); }}
                            disabled={len(recs) == 0}
                        >+ Add a meal</button>)}
                </div>
                for (n, day_name) in enumerate(DAYS)
            ]}
        </div>
    </section>;
}
