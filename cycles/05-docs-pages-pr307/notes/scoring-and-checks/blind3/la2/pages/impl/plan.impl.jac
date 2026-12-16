impl page -> JsxPage {
    has slots: list[SlotView] = [];
    has recipes: list[RecipeSummary] = [];
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "0";
    has pick: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has add_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            slots = await week_plan();
            recipes = await list_recipes();
            shop = await shopping_list();
        } except RemoteError as err {
            load_error = f"Couldn't load your week: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        count = float(servings) if servings.strip() != "" else 0.0;
        if pick == "" {
            add_error = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count <= 0 {
            add_error = "Servings must be more than 0.";
            return;
        }
        adding = True;
        add_error = "";
        try {
            done = await plan_meal(int(day), pick, count);
            if done.ok {
                await load();
            } else {
                add_error = done.error;
            }
        } except RemoteError as err {
            add_error = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def drop(slot_id: str) {
        try {
            await unplan(slot_id);
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't remove it: {err.detail}";
        }
    }

    async def clear {
        if not window.confirm("Clear every meal from this week?") {
            return;
        }
        try {
            await clear_week();
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't clear the week: {err.detail}";
        }
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>Put recipes on days. The shopping list adds up everything the week needs.</p>
            </div>
            {<button type="button" onClick={clear}>Clear week</button> if len(slots) > 0 else None}
        </div>
        <Notice text={load_error} onRetry={load} />
        <section className="card">
            <form className="row" style={{"alignItems": "flex-end"}} onSubmit={add}>
                <label className="field" style={{"flex": "1", "minWidth": "130px"}}>Day
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                        {[
                            <option key={n} value={str(n)}>{d}</option>
                            for (n, d) in enumerate(DAYS)
                        ]}
                    </select></label>
                <label className="field" style={{"flex": "3", "minWidth": "180px"}}>Recipe
                    <select value={pick} onChange={lambda (e: any) { pick = e.target.value; }}>
                        <option value="">Choose…</option>
                        {[<option key={r.id} value={r.id}>{r.name}</option> for r in recipes]}
                    </select></label>
                <label className="field" style={{"flex": "1", "minWidth": "100px"}}>Servings
                    <input
                        inputMode="decimal"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
                <button className="primary" type="submit" disabled={adding}>
                    {"Adding…" if adding else "Add to week"}
                </button>
            </form>
            {<div className="notice error" role="alert" style={{"marginTop": "0.75rem"}}>
                {add_error}
            </div>
                if add_error != ""
                else None}
            {<p
                className="small muted"
                style={{"marginTop": "0.75rem"}}
            >You have no recipes yet. <Link to="/recipes">Make one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
        </section>
        {<Spinner label="Loading your week…" /> if loading and len(slots) == 0 else None}
        <div className="days" style={{"marginTop": "1rem"}}>
            {[
                <section key={n} className="day" aria-label={d}>
                    <h3>{d}</h3>
                    {[
                        <div key={s.id} className="slot">
                            <div className="slot-head">
                                <Link to={f"/recipe/{s.recipe_id}"}>{s.recipe_name}</Link>
                                <button
                                    className="slot-x"
                                    type="button"
                                    aria-label={f"Remove {s.recipe_name} from {d}"}
                                    title="Remove"
                                    onClick={lambda { drop(s.id) }}
                                >✕</button>
                            </div>
                            <div className="small muted">{amount(s.servings)} {"serving"
                                    if s.servings == 1
                                    else "servings"} · {money(s.cost)}</div>
                        </div>
                        for s in slots
                        if s.day == n
                    ]}
                    {<p className="small muted">Nothing planned</p>
                        if len([s for s in slots if s.day == n]) == 0
                        else None}
                </section>
                for (n, d) in enumerate(DAYS)
            ]}
        </div>
        <section className="card" style={{"marginTop": "1rem"}} aria-labelledby="shop-head">
            <div className="spread">
                <h2 id="shop-head">Shopping list</h2>
                {<div className="stats">
                    <div className="stat">
                        <b>{money(shop.total)}</b>
                        <span>for {shop.meals} {"meal" if shop.meals == 1 else "meals"}</span>
                    </div>
                </div>
                    if shop is not None and len(shop.lines) > 0
                    else None}
            </div>
            {<p className="empty">Plan some meals and their ingredients appear here, added up.</p>
                if shop is None or len(shop.lines) == 0
                else <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                                <th>For</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={l.ingredient_id}>
                                    <td><b>{l.name}</b></td>
                                    <td className="num">{amount(l.quantity)} {l.unit}</td>
                                    <td className="num">{money(l.cost)}</td>
                                    <td className="small muted">{", ".join(l.recipes)}</td>
                                </tr>
                                for l in shop.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td><b>Total</b></td>
                                <td></td>
                                <td className="num"><b>{money(shop.total)}</b></td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>}
        </section>
    </div>;
}
