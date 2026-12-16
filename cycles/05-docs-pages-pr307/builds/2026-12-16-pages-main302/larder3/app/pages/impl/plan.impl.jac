impl page -> JsxPage {
    has plan: PlanView | None = None;
    has recipesList: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has actionProblem: str = "";
    has day: str = "Monday";
    has pick: str = "";
    has servings: str = "2";
    has busy: bool = False;
    has edits: dict[str, str] = {};

    async def load {
        loading = True;
        problem = "";
        try {
            got: PlanView = await get_plan();
            plan = got;
            recipesList = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load your week plan: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        if pick == "" {
            actionProblem = "Choose a recipe to put on the plan.";
            return;
        }
        count = 0.0;
        try {
            count = float(servings.strip());
        } except Exception {
            actionProblem = "Servings must be a number.";
            return;
        }
        busy = True;
        actionProblem = "";
        try {
            plan = await plan_meal(day, pick, count);
        } except RemoteError as err {
            actionProblem = err.detail;
        }
        busy = False;
    }

    async def change(m: MealView) {
        text = edits.get(m.id, "");
        if text == "" {
            return;
        }
        count = 0.0;
        try {
            count = float(text);
        } except Exception {
            actionProblem = "Servings must be a number.";
            return;
        }
        actionProblem = "";
        try {
            plan = await change_meal(m.id, count);
            edits = {k: v for (k, v) in edits.items() if k != m.id};
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    async def drop(m: MealView) {
        actionProblem = "";
        try {
            plan = await drop_meal(m.id);
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    async def clearAll {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            plan = await clear_plan();
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    count = sum([len(d.meals) for d in plan.days]) if plan is not None else 0;

    return <div>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="sub">Put recipes on days, with how many servings you will cook.</p>
            </div>
            <div className="row">
                {<span className="muted">Week's cost <strong style={{"color": "var(--text)"}}>
                        {money(plan.total)}
                    </strong></span>
                    if plan is not None
                    else None}
                <Link to="/shopping" className="btn primary">Shopping list</Link>
            </div>
        </div>
        <Problem message={problem} onRetry={load} />
        {<Loading text="Loading your week…" /> if loading and plan is None else None}
        <form
            className="card row"
            style={{"alignItems": "flex-end", "marginBottom": "1rem"}}
            onSubmit={add}
        >
            <label className="field">Day
                <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                    {[<option key={d} value={d}>{d}</option> for d in DAYS]}
                </select></label>
            <label className="field" style={{"flex": "1", "minWidth": "12rem"}}>Recipe
                <select value={pick} onChange={lambda (e: any) { pick = e.target.value; }}>
                    <option value="">Choose…</option>
                    {[
                        <option key={r.id} value={r.id}>{r.name} ({money(
                                r.cost_per_serving
                            )} a serving)</option>
                        for r in recipesList
                    ]}
                </select></label>
            <label className="field" style={{"width": "6rem"}}>Servings
                <input
                    value={servings}
                    inputMode="decimal"
                    onInput={lambda (e: any) { servings = e.target.value; }}
                /></label>
            <button type="submit" className="primary" disabled={busy}>
                {"Adding…" if busy else "Add to plan"}
            </button>
        </form>
        {<p className="muted" style={{"marginTop": "-0.5rem"}}>You have no recipes yet. <Link
                to="/"
            >Make one</Link> first.</p>
            if not loading and len(recipesList) == 0
            else None}
        {<div className="notice error" role="alert" style={{"marginBottom": "1rem"}}>
            <span>{actionProblem}</span>
            <button className="small" onClick={lambda { actionProblem = ""; }}>Dismiss</button>
        </div>
            if actionProblem != ""
            else None}
        {<div className="week">
            {[
                <section key={d.day} className="card day" aria-label={d.day}>
                    <h3>{d.day}</h3>
                    {<p
                        className="muted"
                        style={{"fontSize": "0.85rem", "margin": 0}}
                    >Nothing planned</p>
                        if len(d.meals) == 0
                        else None}
                    <ul>
                        {[
                            <li key={m.id}>
                                <div className="spread" style={{"flexWrap": "nowrap"}}>
                                    <Link to={"/recipe/" + m.recipe_id}>
                                        <strong>{m.recipe}</strong>
                                    </Link>
                                    <button
                                        className="small ghost danger"
                                        style={{"padding": "0 0.3rem", "minHeight": "1.4rem"}}
                                        aria-label={"Take " + m.recipe + " off " + d.day}
                                        onClick={lambda { drop(m) }}
                                    >✕</button>
                                </div>
                                <div
                                    className="row"
                                    style={{"gap": "0.3rem", "flexWrap": "nowrap"}}
                                >
                                    <input
                                        aria-label={"Servings of " + m.recipe + " on " + d.day}
                                        style={{"width": "3.6rem", "minHeight": "1.8rem", "padding": "0.1rem 0.35rem"}}
                                        value={edits.get(m.id, amount(m.servings))}
                                        inputMode="decimal"
                                        onInput={lambda (e: any) { edits = {**edits, m.id: e.target.value}; }}
                                        onBlur={lambda { change(m) }}
                                        onKeyDown={lambda (e: any) {
                                            if e.key == "Enter" {
                                                e.target.blur();
                                            }
                                        }}
                                    />
                                    <span
                                        className="muted"
                                        style={{"fontSize": "0.8rem"}}
                                    >servings</span>
                                    <span style={{"marginLeft": "auto", "fontSize": "0.85rem"}}>
                                        {money(m.cost)}
                                    </span>
                                </div>
                            </li>
                            for m in d.meals
                        ]}
                    </ul>
                </section>
                for d in plan.days
            ]}
        </div>
            if plan is not None
            else None}
        {<div style={{"marginTop": "1rem"}}>
            <button className="danger" onClick={clearAll}>Clear the week</button>
        </div>
            if count > 0
            else None}
    </div>;
}
