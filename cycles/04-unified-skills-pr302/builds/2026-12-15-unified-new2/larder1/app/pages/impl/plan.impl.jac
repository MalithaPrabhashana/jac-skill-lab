impl page -> JsxPage {
    has entries: list[PlanEntry] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has picks: dict[str, str] = {};
    has amounts: dict[str, str] = {};
    has day_problem: dict[str, str] = {};

    async def load {
        loading = True;
        problem = "";
        try {
            entries = await list_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def tell(day: str, text: str) {
        day_problem = {**day_problem, day: text};
    }

    async def add(day: str) {
        tell(day, "");
        pick = picks.get(day, "");
        if pick == "" {
            tell(day, "Choose a recipe.");
            return;
        }
        q = parseFloat(amounts.get(day, "") or "0");
        if isNaN(q) or q <= 0 {
            tell(day, "Give a number of servings.");
            return;
        }
        try {
            entries = await add_to_plan(day, pick, q);
            picks = {**picks, day: ""};
            amounts = {**amounts, day: ""};
        } except RemoteError as err {
            tell(day, err.detail);
        }
    }

    async def change(e: PlanEntry, text: str) {
        q = parseFloat(text);
        if isNaN(q) or q == e.servings {
            return;
        }
        try {
            entries = await change_plan_servings(e.id, q);
        } except RemoteError as err {
            tell(e.day, err.detail);
        }
    }

    async def drop(e: PlanEntry) {
        try {
            entries = await remove_from_plan(e.id);
        } except RemoteError as err {
            tell(e.day, err.detail);
        }
    }

    async def clear_all {
        if not window.confirm("Clear every day of the plan?") {
            return;
        }
        try {
            entries = await clear_plan();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    def pick_recipe(day: str, id: str) {
        picks = {**picks, day: id};
        if amounts.get(day, "") == "" {
            found = [r for r in recipes if r.id == id];
            if len(found) > 0 {
                amounts = {**amounts, day: str(found[0].servings)};
            }
        }
    }

    week_cost = sum([e.cost for e in entries]);

    return <section>
        <div className="row between">
            <h1>Week plan</h1>
            <div className="row">
                <Link to="/shopping" className="btn primary">Shopping list</Link>
                {<button className="ghost danger" onClick={clear_all}>Clear week</button>
                    if len(entries) > 0
                    else None}
            </div>
        </div>
        <div className="kv">
            <div>
                <span className="muted small">Planned dishes</span>
                <strong>{str(len(entries))}</strong>
            </div>
            <div>
                <span className="muted small">The week costs</span>
                <strong>{money(week_cost)}</strong>
            </div>
        </div>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner /> if loading else None}
        {<p className="muted">You have no recipes yet. <Link
                to="/recipes"
            >Create one</Link> or <Link to="/import">import one</Link> to plan your week.</p>
            if not loading and len(recipes) == 0 and problem == ""
            else None}
        <div className="days">
            {[
                <div key={day} className="card day">
                    <h2>{day}</h2>
                    {[
                        <div key={e.id} className="planned">
                            <div className="grow">
                                <Link to={"/recipe/" + e.recipe_id}>{e.recipe}</Link>
                                <div className="muted small">{money(e.cost)}</div>
                            </div>
                            <input
                                className="num tiny"
                                aria-label={"Servings of " + e.recipe + " on " + day}
                                defaultValue={qty_text(e.servings)}
                                onBlur={lambda (ev: any) { change(e, ev.target.value) }}
                            />
                            <span className="muted small">serv.</span>
                            <button
                                className="ghost small danger"
                                aria-label={"Remove " + e.recipe + " from " + day}
                                onClick={lambda { drop(e) }}
                            >✕</button>
                        </div>
                        for e in entries
                        if e.day == day
                    ]}
                    {<div className="add-plan">
                        <select
                            aria-label={"Recipe for " + day}
                            value={picks.get(day, "")}
                            onChange={lambda (ev: any) { pick_recipe(day, ev.target.value); }}
                        >
                            <option value="">Add a recipe…</option>
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                        </select>
                        <input
                            className="num tiny"
                            aria-label={"Servings for " + day}
                            placeholder="serv."
                            inputMode="decimal"
                            value={amounts.get(day, "")}
                            onInput={lambda (ev: any) { amounts = {**amounts, day: ev.target.value}; }}
                        />
                        <button className="small" onClick={lambda { add(day) }}>Add</button>
                    </div>
                        if len(recipes) > 0
                        else None}
                    <ErrorBox message={day_problem.get(day, "")} />
                </div>
                for day in DAYS
            ]}
        </div>
    </section>;
}
