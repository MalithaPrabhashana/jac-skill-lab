impl PlanLine(item: PlanEntry, onSave: any, onRemove: any) -> JsxElement {
    has servings: str = amount(item.servings);
    has busy: bool = False;

    edited = servings != amount(item.servings);

    async def save {
        busy = True;
        await onSave(item, servings);
        busy = False;
    }

    return <div className="plan-item">
        <div>
            <Link to={"/recipe/" + item.recipe_id}>{item.name}</Link>
            <div className="muted" style={{"fontSize": "0.85rem"}}>{money(item.cost)}</div>
        </div>
        <div
            className="row"
            style={{"flexWrap": "nowrap", "gap": "0.3rem", "flex": "0 0 auto", "alignItems": "center"}}
        >
            <input
                type="number"
                min="0"
                step="any"
                value={servings}
                style={{"width": "64px"}}
                aria-label={"Servings of " + item.name}
                onInput={lambda (e: any) { servings = e.target.value; }}
            />
            {<button className="small" disabled={busy} onClick={save}>Save</button>
                if edited
                else None}
            <button
                className="danger small"
                aria-label={"Remove " + item.name}
                onClick={lambda { onRemove(item) }}
            >✕</button>
        </div>
    </div>;
}

impl page -> JsxPage {
    has week: Week | None = None;
    has choices: list[RecipeRow] = [];
    has problem: str = "";
    has said: str = "";
    has day: str = "0";
    has picked: str = "";
    has servings: str = "2";
    has busy: bool = False;

    async def load {
        try {
            got: Week = await week_plan();
            week = got;
            rows: list[RecipeRow] = await recipes();
            choices = rows;
            problem = "";
        } except RemoteError as err {
            problem = "Couldn't load your week: " + err.detail;
        }
    }

    async can with entry {
        await load();
    }

    async def settle(out: Outcome) {
        if out.ok {
            said = out.message;
            problem = "";
            await load();
        } else {
            problem = out.message;
            said = "";
        }
    }

    async def add(e: any) {
        e.preventDefault();
        if picked == "" {
            problem = "Pick a recipe to plan.";
            return;
        }
        busy = True;
        try {
            out: Outcome = await plan_recipe(
                int(day), picked, float(servings) if servings.strip() != "" else 0.0
            );
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't plan it: " + err.detail;
        }
        busy = False;
    }

    async def change(item: PlanEntry, text: str) {
        try {
            out: Outcome = await set_planned(item.id, float(text) if text.strip() != "" else 0.0);
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't save: " + err.detail;
        }
    }

    async def drop(item: PlanEntry) {
        try {
            out: Outcome = await unplan(item.id);
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't remove it: " + err.detail;
        }
    }

    async def clear {
        if not window.confirm("Take every recipe off this week's plan?") {
            return;
        }
        try {
            out: Outcome = await clear_week();
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't clear the week: " + err.detail;
        }
    }

    if week is None {
        return <>
            <Notice text={problem} kind="error" />
            {<Loading text="Loading your week…" /> if problem == "" else None}
        </>;
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="sub">
                    {f"{sum([len(d.entries) for d in week.days])} meals planned, costing "
                        f"{money(week.total)} in all."}
                </p>
            </div>
            <div className="row" style={{"flex": "0 0 auto"}}>
                <Link to="/shopping" className="button narrow">Shopping list</Link>
                <button className="ghost narrow" onClick={clear}>Clear week</button>
            </div>
        </div>
        <Notice text={problem} kind="error" />
        <Notice text={said} kind="ok" />
        <form className="card" onSubmit={add}>
            <h2>Plan a recipe</h2>
            {<p className="muted">You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> or <Link to="/paste">paste one in</Link>.</p>
                if len(choices) == 0
                else <div className="row">
                    <label className="field narrow">Day
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                            {[
                                <option key={str(n)} value={str(n)}>{d}</option>
                                for (n, d) in enumerate(DAYS)
                            ]}
                        </select></label>
                    <label className="field">Recipe
                    <select value={picked} onChange={lambda (e: any) { picked = e.target.value; }}>
                            <option value="">Choose…</option>
                            {[
                                <option key={r.id} value={r.id}>
                                    {f"{r.name} ({money(r.cost_per_serving)} a serving)"}
                                </option>
                                for r in choices
                            ]}
                        </select></label>
                    <label className="field narrow">Servings
                    <input
                            type="number"
                            min="0"
                            step="any"
                            value={servings}
                            style={{"width": "90px"}}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <div className="narrow">
                        <button type="submit" disabled={busy}>
                            {"Adding…" if busy else "Add to plan"}
                        </button>
                    </div>
                </div>}
        </form>
        <div className="days">
            {[
                <div key={d.name} className="card day">
                    <h3>
                        <span>{d.name}</span>
                        <span className="muted">{money(d.cost) if len(d.entries) > 0 else ""}</span>
                    </h3>
                    {<p className="muted" style={{"margin": "0"}}>Nothing planned.</p>
                        if len(d.entries) == 0
                        else <div>
                            {[
                                <PlanLine
                                    key={en.id + amount(en.servings)}
                                    item={en}
                                    onSave={change}
                                    onRemove={drop}
                                />
                                for en in d.entries
                            ]}
                        </div>}
                </div>
                for d in week.days
            ]}
        </div>
    </>;
}
