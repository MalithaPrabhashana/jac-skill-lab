impl page -> JsxPage {
    has week: WeekView | None = None;
    has recipes: list[RecipeSummary] = [];
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "Monday";
    has pick: str = "";
    has servings: str = "2";
    has form_error: str = "";
    has busy: bool = False;
    has shop_loading: bool = False;
    has shop_error: str = "";

    async def load_shop {
        shop_loading = True;
        shop_error = "";
        try {
            shop = await shopping_list();
        } except RemoteError as e {
            shop_error = "Couldn't build the shopping list: " + e.detail;
        }
        shop_loading = False;
    }

    async def load {
        loading = True;
        load_error = "";
        try {
            week = await get_week();
            recipes = await list_recipes();
        } except RemoteError as e {
            load_error = "Couldn't load your week: " + e.detail;
        }
        loading = False;
        await load_shop();
    }

    async can with entry {
        await load();
    }

    async def changed(w: WeekView) {
        week = w;
        await load_shop();
    }

    async def add(e: any) {
        e.preventDefault();
        form_error = "";
        count = float(servings) if servings.strip() != "" else 0.0;
        if pick == "" {
            form_error = "Pick a recipe.";
            return;
        }
        if count != count or count <= 0 {
            form_error = "Enter a number of servings above 0.";
            return;
        }
        busy = True;
        try {
            await changed(await plan_recipe(day, pick, count));
            pick = "";
        } except RemoteError as err {
            form_error = err.detail;
        }
        busy = False;
    }

    async def bump(d: str, p: PlanEntryView, step: float) {
        form_error = "";
        now = p.servings + step;
        try {
            if now <= 0 {
                await changed(await unplan_recipe(d, p.recipe_id));
            } else {
                await changed(await plan_recipe(d, p.recipe_id, now));
            }
        } except RemoteError as err {
            form_error = err.detail;
        }
    }

    async def drop(d: str, p: PlanEntryView) {
        form_error = "";
        try {
            await changed(await unplan_recipe(d, p.recipe_id));
        } except RemoteError as err {
            form_error = err.detail;
        }
    }

    async def clear {
        if not window.confirm("Clear every recipe from this week?") {
            return;
        }
        try {
            await changed(await clear_week());
        } except RemoteError as err {
            form_error = err.detail;
        }
    }

    planned = sum([len(d.entries) for d in week.days]) if week is not None else 0;

    return <>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>Put recipes on days, and get one shopping list for the whole week.</p>
            </div>
            {<button className="btn danger" onClick={clear}>Clear week</button>
                if planned > 0
                else None}
        </div>
        {<Loading text="Loading your week…" /> if loading else None}
        <ErrorBox message={load_error} onRetry={load} />
        {<div className="grid-2">
            <div>
                <section className="card" aria-labelledby="plan-add">
                    <h2 id="plan-add">Add to the week</h2>
                    {<p className="muted">You have no recipes yet. <Link
                            to="/recipes"
                        >Create one</Link> or <Link to="/import">import one with AI</Link>.</p>
                        if len(recipes) == 0
                        else None}
                    <form onSubmit={add}>
                        <div className="row">
                            <div className="field" style={{"flex": "3", "minWidth": "170px"}}>
                                <label htmlFor="plan-recipe">Recipe</label>
                                <select
                                    id="plan-recipe"
                                    value={pick}
                                    onChange={lambda (e: any) { pick = e.target.value; }}
                                >
                                    <option value="">Choose…</option>
                                    {[
                                        <option key={r.id} value={r.id}>{r.name}</option>
                                        for r in recipes
                                    ]}
                                </select>
                            </div>
                            <div className="field" style={{"minWidth": "140px"}}>
                                <label htmlFor="plan-day">Day</label>
                                <select
                                    id="plan-day"
                                    value={day}
                                    onChange={lambda (e: any) { day = e.target.value; }}
                                >{[<option key={d} value={d}>{d}</option> for d in DAYS]}</select>
                            </div>
                            <div className="field" style={{"maxWidth": "110px"}}>
                                <label htmlFor="plan-serves">Servings</label>
                                <input
                                    id="plan-serves"
                                    type="number"
                                    min="0"
                                    step="any"
                                    value={servings}
                                    onInput={lambda (e: any) { servings = e.target.value; }}
                                />
                            </div>
                            <div className="field" style={{"flex": "0 0 auto", "minWidth": "0"}}>
                                <button className="btn primary" type="submit" disabled={busy}>
                                    {"Adding…" if busy else "Add"}
                                </button>
                            </div>
                        </div>
                        <ErrorBox message={form_error} />
                    </form>
                </section>
                <div className="week">
                    {[
                        <section
                            key={d.day}
                            className="card day"
                            aria-labelledby={"day-" + d.day}
                            style={{"marginBottom": "0"}}
                        >
                            <h3 id={"day-" + d.day}>{d.day} <span className="muted small">
                                    {money(sum([p.cost for p in d.entries]))}
                                </span></h3>
                            {<p className="muted small" style={{"margin": "0"}}>Nothing planned.</p>
                                if len(d.entries) == 0
                                else None}
                            <ul className="list">
                                {[
                                    <li key={p.recipe_id}>
                                        <div>
                                            <Link to={"/recipe/" + p.recipe_id}>{p.name}</Link>
                                            <div className="muted small">{amount(
                                                    p.servings, "servings"
                                                )} · {money(p.cost)}</div>
                                        </div>
                                        <div className="actions">
                                            <button
                                                className="btn small"
                                                aria-label={"One serving fewer of " + p.name}
                                                onClick={lambda { bump(d.day, p, -1.0) }}
                                            >−</button>
                                            <button
                                                className="btn small"
                                                aria-label={"One serving more of " + p.name}
                                                onClick={lambda { bump(d.day, p, 1.0) }}
                                            >+</button>
                                            <button
                                                className="btn small danger"
                                                aria-label={"Remove " + p.name + " from " + d.day}
                                                onClick={lambda { drop(d.day, p) }}
                                            >✕</button>
                                        </div>
                                    </li>
                                    for p in d.entries
                                ]}
                            </ul>
                        </section>
                        for d in week.days
                    ]}
                </div>
            </div>
            <section className="card" aria-labelledby="shop-head">
                <h2 id="shop-head">Shopping list</h2>
                {<Loading text="Adding it all up…" /> if shop_loading and shop is None else None}
                <ErrorBox message={shop_error} onRetry={load_shop} />
                {<p className="empty">Plan some meals and everything they need shows up here.</p>
                    if shop is not None and len(shop.items) == 0
                    else None}
                {<>
                    <div className="stats" style={{"marginBottom": "0.75rem"}}>
                        <div className="stat">
                            <span className="muted small">Week total</span>
                            <b>{money(shop.total)}</b>
                        </div>
                        <div className="stat">
                            <span className="muted small">Meals</span>
                            <b>{shop.meals}</b>
                        </div>
                        <div className="stat">
                            <span className="muted small">Ingredients</span>
                            <b>{len(shop.items)}</b>
                        </div>
                    </div>
                    <div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>Ingredient</th>
                                    <th className="num">Amount</th>
                                    <th className="num">Cost</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={s.id}>
                                        <td>{s.name}</td>
                                        <td className="num">
                                            {amount(round(s.quantity, 2), s.unit)}
                                        </td>
                                        <td className="num">{money(s.cost)}</td>
                                    </tr>
                                    for s in shop.items
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <th>Total</th>
                                    <th></th>
                                    <th className="num">{money(shop.total)}</th>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </>
                    if shop is not None and len(shop.items) > 0
                    else None}
            </section>
        </div>
            if week is not None
            else None}
    </>;
}
