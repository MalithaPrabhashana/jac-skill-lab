impl Meal(item: PlanItem, onServings: any, onRemove: any) -> JsxElement {
    has draft: str = qty_text(item.servings);
    has busy: bool = False;

    async def save(e: any) {
        e.preventDefault();
        busy = True;
        await onServings(item, draft);
        busy = False;
    }

    changed = draft.strip() != qty_text(item.servings);
    return <div className="meal">
        <Link to={"/recipe/" + item.recipe_id}>{item.recipe_name}</Link>
        <form className="meal-ctl" onSubmit={save}>
            <input
                aria-label={"Servings of " + item.recipe_name + " on " + item.day}
                value={draft}
                inputMode="decimal"
                onInput={lambda (e: any) { draft = e.target.value; }}
            />
            <span className="muted">serv.</span>
            {<button className="btn small" type="submit" disabled={busy}>Save</button>
                if changed
                else None}
        </form>
        <div className="meal-ctl">
            <span className="muted">{money(item.cost)}</span>
            <button
                className="btn small ghost danger"
                type="button"
                aria-label={"Remove " + item.recipe_name + " from " + item.day}
                onClick={lambda { onRemove(item) }}
            >Remove</button>
        </div>
    </div>;
}

impl page -> JsxPage {
    has plan: list[PlanItem] = [];
    has recipes: list[RecipeSummary] = [];
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";
    has day: str = "Monday";
    has recipe: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has addProblem: str = "";

    async def load {
        problem = "";
        try {
            plan = await list_plan();
            got: ShoppingList = await shopping_list();
            shop = got;
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load your week: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        addProblem = "";
        if recipe == "" {
            addProblem = "Pick a recipe.";
            return;
        }
        amount = 0.0;
        try {
            amount = float(servings.strip());
        } except ValueError {
            addProblem = "Servings must be a number.";
            return;
        }
        adding = True;
        try {
            done: Outcome = await add_to_plan(day, recipe, amount);
            if done.ok {
                await load();
            } else {
                addProblem = done.error;
            }
        } except RemoteError as err {
            addProblem = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def change_servings(item: PlanItem, text: str) {
        problem = "";
        amount = 0.0;
        try {
            amount = float(text.strip());
        } except ValueError {
            problem = "Servings must be a number.";
            return;
        }
        try {
            done: Outcome = await set_plan_servings(item.id, amount);
            if done.ok {
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't change it: {err.detail}";
        }
    }

    async def drop(item: PlanItem) {
        problem = "";
        try {
            await remove_from_plan(item.id);
            await load();
        } except RemoteError as err {
            problem = f"Couldn't remove it: {err.detail}";
        }
    }

    async def clear {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            await clear_plan();
            await load();
        } except RemoteError as err {
            problem = f"Couldn't clear the plan: {err.detail}";
        }
    }

    if loading {
        return <section className="page"><Loading text="Loading your week…" /></section>;
    }
    week_cost = sum([p.cost for p in plan]);
    return <section className="page">
        <div className="head-row">
            <div className="page-head">
                <h1>Week plan</h1>
                <p className="muted">Put recipes on days, and Larder works out the shopping.</p>
            </div>
            {<button className="btn danger" type="button" onClick={clear}>Clear the week</button>
                if len(plan) > 0
                else None}
        </div>
        <form className="card inline-form" onSubmit={add}>
            <label className="field">
                <span>Day</span>
                <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                    {[<option key={d} value={d}>{d}</option> for d in DAYS]}
                </select>
            </label>
            <label className="field" style={{"flex": "2 1 220px"}}>
                <span>Recipe</span>
                <select value={recipe} onChange={lambda (e: any) { recipe = e.target.value; }}>
                    <option value="">Choose…</option>
                    {[
                        <option key={r.id} value={r.id}>{r.name} ({money(
                                r.cost_per_serving
                            )} / serving)</option>
                        for r in recipes
                    ]}
                </select>
            </label>
            <label className="field" style={{"flex": "0 1 110px"}}>
                <span>Servings</span>
                <input
                    value={servings}
                    inputMode="decimal"
                    onInput={lambda (e: any) { servings = e.target.value; }}
                />
            </label>
            <button className="btn primary" type="submit" disabled={adding}>
                {"Adding…" if adding else "Add to plan"}
            </button>
            {<p className="hint" style={{"flexBasis": "100%"}}>You have no recipes yet. <Link
                    to="/"
                >Create one</Link> first.</p>
                if len(recipes) == 0
                else None}
            <div style={{"flexBasis": "100%"}}><Problem message={addProblem} /></div>
        </form>
        <Problem message={problem} onRetry={load} />
        <div className="week">
            {[
                <div key={d} className="day">
                    <h3>{d}</h3>
                    {[
                        <Meal
                            key={p.id + str(p.servings)}
                            item={p}
                            onServings={change_servings}
                            onRemove={drop}
                        />
                        for p in plan
                        if p.day == d
                    ]}
                    {<span className="hint">Nothing planned</span>
                        if len([p for p in plan if p.day == d]) == 0
                        else None}
                </div>
                for d in DAYS
            ]}
        </div>
        <div className="card">
            <div className="list-head">
                <h2>Shopping list</h2>
                <span className="muted">{len(plan)} meal{"" if len(plan) == 1 else "s"} · {money(
                        week_cost
                    )} for the week</span>
            </div>
            {<p className="empty">Plan some meals and the ingredients they need show up here.</p>
                if shop is None or len(shop.lines) == 0
                else <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={x.id}>
                                    <td><strong>{x.name}</strong> {<Chips items={x.allergens} />
                                            if len(x.allergens) > 0
                                            else None}</td>
                                    <td className="num">{qty_text(round(x.qty, 2))} {x.unit}</td>
                                    <td className="num">{money(x.cost)}</td>
                                </tr>
                                for x in shop.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td colSpan={2}>Total</td>
                                <td className="num">{money(shop.total)}</td>
                            </tr>
                        </tfoot>
                    </table>
                </div>}
        </div>
    </section>;
}
