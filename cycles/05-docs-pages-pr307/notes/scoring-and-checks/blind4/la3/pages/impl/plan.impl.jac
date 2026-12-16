impl page -> JsxPage {
    has meals: list[MealView] = [];
    has shop: ShoppingList | None = None;
    has choices: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "Monday";
    has pick: str = "";
    has servings: str = "2";
    has busy: bool = False;
    has form_error: str = "";
    has got: list[str] = [];

    async def load {
        loading = True;
        load_error = "";
        try {
            meals = await plan();
            listed: ShoppingList = await shopping_list();
            shop = listed;
            got = [s.id for s in listed.items if s.got];
            choices = await recipes();
        } except RemoteError as failure {
            load_error = "Couldn't load your week: " + failure.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        count = parseFloat(servings);
        if pick == "" {
            form_error = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count <= 0 {
            form_error = "Servings must be more than zero.";
            return;
        }
        busy = True;
        form_error = "";
        try {
            r: Outcome = await add_meal(day, pick, count);
            if r.ok {
                pick = "";
                await load();
            } else {
                form_error = r.error;
            }
        } except RemoteError as failure {
            form_error = "Couldn't add it: " + failure.detail;
        }
        busy = False;
    }

    async def take_off(id: str) {
        try {
            r: Outcome = await remove_meal(id);
            if not r.ok {
                load_error = r.error;
            }
            await load();
        } except RemoteError as failure {
            load_error = "Couldn't remove it: " + failure.detail;
        }
    }

    async def restart {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            await clear_week();
            got = [];
            await load();
        } except RemoteError as failure {
            load_error = "Couldn't clear the week: " + failure.detail;
        }
    }

    async def tick(id: str) {
        before = got;
        now = id not in got;
        got = got + [id] if now else [x for x in got if x != id];
        try {
            r: Outcome = await mark_got(id, now);
            if not r.ok {
                got = before;
                load_error = r.error;
            }
        } except RemoteError as failure {
            got = before;
            load_error = "Couldn't save that tick: " + failure.detail;
        }
    }

    week_cost = sum([m.cost for m in meals]);

    return <>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                >Put recipes on days. The shopping list adds up everything they need, sub-recipes included.</p>
            </div>
            <div className="actions no-print">
                {<button className="danger" onClick={restart}>Clear week</button>
                    if len(meals) > 0
                    else None}
            </div>
        </div>
        <ErrorNote message={load_error} onRetry={load} />
        <section className="card no-print" style={{"marginBottom": "1rem"}} aria-label="Add a meal">
            <form className="form" onSubmit={add}>
                <div className="field-row" style={{"alignItems": "end"}}>
                    <label>Day
                        <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                            {[<option key={d} value={d}>{d}</option> for d in DAYS]}
                        </select></label>
                    <label>Recipe
                        <select
                            value={pick}
                            onChange={lambda (e: any) {
                                pick = e.target.value;
                                form_error = "";
                            }}
                        >
                            <option value="">Choose…</option>
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in choices]}
                        </select></label>
                    <label>Servings
                        <input
                            type="number"
                            min="0.5"
                            step="any"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        /></label>
                    <button className="primary" type="submit" disabled={busy}>
                        {"Adding…" if busy else "Add to the week"}
                    </button>
                </div>
                {<p className="muted small">You have no recipes yet. <Link
                        to="/recipes"
                    >Make one first</Link>.</p>
                    if not loading and len(choices) == 0
                    else None}
                <ErrorNote message={form_error} />
            </form>
        </section>
        {<Loading label="Loading your week…" />
            if loading and len(meals) == 0
            else <div className="week no-print" style={{"marginBottom": "1rem"}}>
                {[
                    <section key={d} className="card day" aria-label={d}>
                        <h3>{d}</h3>
                        {[
                            <div key={m.id} className="meal">
                                <div>
                                    <Link to={"/recipe/" + m.recipe_id}>{m.recipe_name}</Link>
                                    <div className="muted small">{quantity(m.servings)} {"serving"
                                            if m.servings == 1
                                            else "servings"} · {money(m.cost)}</div>
                                </div>
                                <button
                                    className="ghost small"
                                    aria-label={"Take " + m.recipe_name + " off " + d}
                                    title="Take off the plan"
                                    onClick={lambda { take_off(m.id) }}
                                >✕</button>
                            </div>
                            for m in meals
                            if m.day == d
                        ]}
                        {<p className="muted small">Nothing planned</p>
                            if len([m for m in meals if m.day == d]) == 0
                            else None}
                    </section>
                    for d in DAYS
                ]}
            </div>}
        <section className="card" aria-labelledby="shophead">
            <div className="card-head">
                <div>
                    <h2 id="shophead">Shopping list</h2>
                    <p className="muted small">{len(meals)} {"meal"
                            if len(meals) == 1
                            else "meals"} this week · {money(week_cost)} of food</p>
                </div>
                {<button className="no-print" onClick={lambda { window.print(); }}>Print</button>
                    if shop is not None and len(shop.items) > 0
                    else None}
            </div>
            {<Loading label="Adding up the week…" />
                if shop is None and loading
                else (
                    <div className="empty">Plan a meal and its ingredients show up here.</div>
                        if shop is None or len(shop.items) == 0
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr>
                                        <th><span className="sr-only">Got it</span></th>
                                        <th>Ingredient</th>
                                        <th className="num">Quantity</th>
                                        <th className="num">Cost</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr
                                            key={s.id}
                                            style={{"opacity": "0.5" if s.id in got else "1"}}
                                        >
                                            <td style={{"width": "2rem"}}>
                                                <input
                                                    type="checkbox"
                                                    aria-label={"Got " + s.name}
                                                    style={{"width": "1.1rem", "minHeight": "1.1rem"}}
                                                    checked={s.id in got}
                                                    onChange={lambda { tick(s.id) }}
                                                />
                                            </td>
                                            <td>
                                                <strong
                                                    style={{"textDecoration": "line-through" if s.id in got else "none"}}
                                                >{s.name}</strong>
                                                <div className="muted small">for {", ".join(
                                                        s.recipes
                                                    )}</div>
                                            </td>
                                            <td className="num">{quantity(s.quantity)} <span
                                                    className="muted small"
                                                >{s.unit}</span></td>
                                            <td className="num">{money(s.cost)}</td>
                                        </tr>
                                        for s in shop.items
                                    ]}
                                    <tr className="total-row">
                                        <td></td>
                                        <td>Total</td>
                                        <td></td>
                                        <td className="num">{money(shop.total)}</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                )}
        </section>
    </>;
}
