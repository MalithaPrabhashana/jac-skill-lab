impl PlannedRow(e: PlanEntry, onServings: any, onRemove: any) -> JsxElement {
    has draft: str = amount(e.servings);
    has busy: bool = False;

    async def save {
        value = float(draft.strip() or "nan");
        if not (value > 0) or value == e.servings {
            draft = amount(e.servings);
            return;
        }
        busy = True;
        await onServings(e.id, value);
        busy = False;
    }

    async def keys(ev: any) {
        if ev.key == "Enter" {
            ev.preventDefault();
            await save();
        }
    }

    return <li className="planned">
        <div className="planned-top">
            <Link to={"/recipe/" + e.recipe_id} className="planned-name">{e.recipe}</Link>
            <button
                type="button"
                className="icon-x"
                aria-label={"Remove " + e.recipe}
                title="Remove"
                onClick={lambda { onRemove(e.id) }}
            >×</button>
        </div>
        <div className="planned-meta">
            <input
                aria-label={"Servings of " + e.recipe}
                inputMode="decimal"
                value={draft}
                disabled={busy}
                onInput={lambda (ev: any) { draft = ev.target.value; }}
                onBlur={save}
                onKeyDown={keys}
            />
            <span className="muted">servings</span>
            <span className="planned-cost">{money(e.cost)}</span>
        </div>
        {<div className="chips">
            {[<span key={a} className="chip">{a}</span> for a in e.allergens]}
        </div>
            if len(e.allergens) > 0
            else None}
    </li>;
}

impl AddToDay(day: str, recipes: list[RecipeSummary], onAdd: any) -> JsxElement {
    has picked: str = "";
    has servings: str = "";
    has busy: bool = False;

    async def submit(ev: any) {
        ev.preventDefault();
        if picked == "" {
            return;
        }
        chosen = [r for r in recipes if r.id == picked];
        count = float(servings.strip() or "nan");
        if not (count > 0) {
            count = float(chosen[0].servings) if len(chosen) > 0 else 1.0;
        }
        busy = True;
        ok = await onAdd(day, picked, count);
        if ok {
            picked = "";
            servings = "";
        }
        busy = False;
    }

    return <form className="add-plan" onSubmit={submit}>
        <select
            aria-label={"Recipe for " + day}
            value={picked}
            onChange={lambda (ev: any) { picked = ev.target.value; }}
        >
            <option value="">Add a recipe…</option>
            {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
        </select>
        {<div className="add-plan-row">
            <input
                aria-label="Servings"
                inputMode="decimal"
                placeholder="servings"
                value={servings}
                onInput={lambda (ev: any) { servings = ev.target.value; }}
            />
            <button type="submit" className="btn btn-primary btn-small" disabled={busy}>
                {"Adding…" if busy else "Add"}
            </button>
        </div>
            if picked != ""
            else None}
    </form>;
}

impl page -> JsxPage {
    has days: list[PlanDay] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            days = await get_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = "Couldn't load your week: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(day: str, recipe_id: str, servings: float) -> bool {
        try {
            days = await plan_recipe(day, recipe_id, servings);
            problem = "";
            return True;
        } except RemoteError as err {
            problem = err.detail;
        }
        return False;
    }

    async def set_servings(id: str, servings: float) {
        try {
            days = await change_planned(id, servings);
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def remove(id: str) {
        try {
            days = await unplan(id);
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def clear {
        if not window.confirm("Take every recipe off this week's plan?") {
            return;
        }
        try {
            days = await clear_plan();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    total = sum([d.cost for d in days]);
    dishes = sum([len(d.entries) for d in days]);
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p className="muted">
                    {f"{dishes} {'dish' if dishes == 1 else 'dishes'} planned · {money(total)} for "
                        f"the week"
                        if dishes > 0
                        else "Put recipes on the days you'll cook them."}
                </p>
            </div>
            <div className="actions">
                {<button type="button" className="btn btn-ghost" onClick={clear}>Clear week</button>
                    if dishes > 0
                    else None}
                <Link to="/shopping" className="btn btn-primary">Shopping list</Link>
            </div>
        </div>
        {<Spinner label="Loading your week…" /> if loading else None}
        {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
        {<p className="empty card">You have no recipes yet. <Link
                to="/recipes"
            >Create one</Link> or <Link to="/import">paste one</Link> first.</p>
            if not loading and len(recipes) == 0 and problem == ""
            else None}
        <div className="week">
            {[
                <article key={d.day} className="day">
                    <header className="day-head">
                        <h2>{d.day}</h2>
                        {<span className="muted">{money(d.cost)}</span>
                            if len(d.entries) > 0
                            else None}
                    </header>
                    <ul className="planned-list">
                        {[
                            <PlannedRow
                                key={e.id + ":" + str(e.servings)}
                                e={e}
                                onServings={set_servings}
                                onRemove={remove}
                            />
                            for e in d.entries
                        ]}
                    </ul>
                    {<AddToDay day={d.day} recipes={recipes} onAdd={add} />
                        if len(recipes) > 0
                        else None}
                </article>
                for d in days
            ]}
        </div>
    </section>;
}
