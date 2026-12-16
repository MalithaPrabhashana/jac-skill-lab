impl page -> JsxPage {
    has week: list[PlanDay] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has failure: str = "";
    has day: str = "Monday";
    has recipe: str = "";
    has servings: str = "2";
    has problem: str = "";
    has told: str = "";
    has busy: bool = False;

    async def load {
        failure = "";
        try {
            got: list[PlanDay] = await get_plan();
            recs: list[RecipeSummary] = await list_recipes();
            week = got;
            recipes = recs;
        } except RemoteError as err {
            failure = f"Couldn't load your week: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        problem = "";
        told = "";
        amount = parseFloat(servings);
        if recipe == "" {
            problem = "Pick a recipe.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            problem = "Enter how many servings, above zero.";
            return;
        }
        busy = True;
        try {
            done: Outcome = await plan_recipe(day, recipe, amount);
            if done.ok {
                told = done.message;
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't add it: {err.detail}";
        }
        busy = False;
    }

    async def resize(dish: PlanEntry, value: str) {
        amount = parseFloat(value);
        if isNaN(amount) or amount == dish.servings {
            return;
        }
        problem = "";
        try {
            done: Outcome = await change_servings(dish.id, amount);
            if not done.ok {
                problem = done.message;
            }
            await load();
        } except RemoteError as err {
            problem = f"Couldn't change it: {err.detail}";
        }
    }

    async def take_off(dish: PlanEntry) {
        problem = "";
        told = "";
        try {
            done: Outcome = await unplan(dish.id);
            if not done.ok {
                problem = done.message;
            }
            await load();
        } except RemoteError as err {
            problem = f"Couldn't remove it: {err.detail}";
        }
    }

    async def clear_all {
        if not window.confirm("Clear every dish from this week?") {
            return;
        }
        try {
            done: Outcome = await clear_plan();
            told = done.message;
            await load();
        } except RemoteError as err {
            problem = f"Couldn't clear the week: {err.detail}";
        }
    }

    total = sum([d.cost for d in week]);
    planned = sum([len(d.entries) for d in week]);

    form = <form className="card row wrap" onSubmit={add}>
        <label className="field">Day
            <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                {[<option key={d} value={d}>{d}</option> for d in WEEK]}
            </select></label>
        <label className="field grow">Recipe
            <select value={recipe} onChange={lambda (e: any) { recipe = e.target.value; }}>
                <option value="">Choose…</option>
                {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
            </select></label>
        <label className="field">Servings
            <input
                className="small"
                inputMode="decimal"
                value={servings}
                onInput={lambda (e: any) { servings = e.target.value; }}
            /></label>
        <button className="btn primary" type="submit" disabled={busy}>
            {"Adding…" if busy else "Add to week"}
        </button>
    </form>;

    days = <div className="days">
        {[
            <div key={d.day} className="card day">
                <div className="row between center">
                    <h3>{d.day}</h3>
                    <span className="muted">{money(d.cost) if len(d.entries) > 0 else ""}</span>
                </div>
                {<p className="muted">Nothing planned.</p>
                    if len(d.entries) == 0
                    else <ul className="list">
                        {[
                            <li key={en.id}>
                                <span className="grow">
                                    <Link to={f"/recipe/{en.recipe_id}"}>{en.recipe}</Link>
                                    <br />
                                    <span className="muted small-text">{money(en.cost)}</span>
                                </span>
                                <input
                                    key={f"{en.id}-{en.servings}"}
                                    className="tiny"
                                    inputMode="decimal"
                                    defaultValue={qty_text(en.servings)}
                                    title="Servings"
                                    aria-label={f"Servings of {en.recipe} on {d.day}"}
                                    onBlur={lambda (e: any) { resize(en, e.target.value) }}
                                    onKeyDown={lambda (e: any) {
                                        if e.key == "Enter" {
                                            e.target.blur();
                                        }
                                    }}
                                />
                                <button
                                    className="btn small danger"
                                    onClick={lambda { take_off(en) }}
                                    title="Remove"
                                >✕</button>
                            </li>
                            for en in d.entries
                        ]}
                    </ul>}
            </div>
            for d in week
        ]}
    </div>;

    body = <Spinner label="Loading your week…" />
        if loading
        else (<ErrorBox message={failure} onRetry={load} /> if failure != "" else days);

    return <section className="stack">
        <div className="row between wrap">
            <div className="head">
                <h1>Week plan</h1>
                <p className="muted">
                    {f"{planned} dish{'' if planned == 1 else 'es'} planned · {money(total)} for "
                        f"the week"}
                </p>
            </div>
            <div className="row">
                <Link to="/shopping" className="btn">🛒 Shopping list</Link>
                {<button className="btn danger" onClick={clear_all}>Clear week</button>
                    if planned > 0
                    else None}
            </div>
        </div>
        {<p className="empty">You have no recipes yet. <Link to="/">Create one</Link> first.</p>
            if (not loading and len(recipes) == 0 and failure == "")
            else form}
        <Notice message={told} />
        {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
        {body}
    </section>;
}
