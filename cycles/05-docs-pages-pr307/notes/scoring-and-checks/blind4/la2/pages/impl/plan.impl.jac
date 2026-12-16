impl page -> JsxPage {
    has entries: list[PlanEntry] = [];
    has shop: ShoppingList = ShoppingList();
    has recipes: list[RecipeCard] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "Monday";
    has target: str = "";
    has servings: str = "";
    has add_error: str = "";
    has adding: bool = False;
    has said: str = "";

    days = [DayPlan(day=d, meals=[e for e in entries if e.day == d]) for d in DAYS];

    async def load {
        loading = True;
        load_error = "";
        try {
            recipes = await list_recipes();
            entries = await week_plan();
            shop = await shopping_list();
        } except RemoteError as err {
            load_error = err.detail;
        }
        loading = False;
    }

    async def refresh {
        try {
            entries = await week_plan();
            shop = await shopping_list();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    def pick_recipe(v: str) {
        target = v;
        picked = [r for r in recipes if r.id == v];
        if len(picked) > 0 {
            servings = str(picked[0].servings);
        }
    }

    async def add(e: any) {
        e.preventDefault();
        amount = parse_number(servings);
        if target == "" {
            add_error = "Pick a recipe.";
            return;
        }
        if amount <= 0.0 {
            add_error = "Enter how many servings, more than 0.";
            return;
        }
        adding = True;
        add_error = "";
        try {
            result: Saved = await plan_recipe(day, target, amount);
            if result.ok {
                said = result.message;
                target = "";
                servings = "";
                await refresh();
            } else {
                add_error = result.message;
            }
        } except RemoteError as err {
            add_error = err.detail;
        }
        adding = False;
    }

    async def drop(meal: PlanEntry) {
        try {
            result: Saved = await unplan(meal.id);
            said = result.message;
            await refresh();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def clear_all {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        try {
            result: Saved = await clear_week();
            said = result.message;
            await refresh();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    def print_list {
        window.print();
    }

    return <section class="page">
        <header class="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    class="muted"
                >Put recipes on days. The shopping list below expands every recipe they use and adds up each ingredient.</p>
            </div>
            <div class="actions no-print">
                <button type="button" class="btn" onClick={print_list}>Print shopping list</button>
                <button
                    type="button"
                    class="btn danger"
                    onClick={clear_all}
                    disabled={len(entries) == 0}
                >Clear week</button>
            </div>
        </header>
        {<Spinner label="Loading your week…" />
            if loading
            else (
                <ErrorNote message={load_error} retry={load} />
                    if load_error != ""
                    else <div>
                        {<Notice message={said} tone="info" /> if said != "" else None}
                        <form class="card stack no-print" onSubmit={add} aria-label="Plan a meal">
                            <h2>Plan a meal</h2>
                            {<p class="muted">You have no recipes yet. <Link
                                    to="/"
                                >Make one first</Link>.</p>
                                if len(recipes) == 0
                                else <div class="row">
                                    <label class="field">
                                        <span>Day</span>
                                        <select
                                            name="day"
                                            value={day}
                                            onChange={lambda (e: any) { day = e.target.value; }}
                                        >{[<option value={d}>{d}</option> for d in DAYS]}</select>
                                    </label>
                                    <label class="field grow">
                                        <span>Recipe</span>
                                        <select
                                            name="recipe"
                                            value={target}
                                            onChange={lambda (e: any) { pick_recipe(e.target.value); }}
                                        >
                                            <option value="">Choose…</option>
                                            {[
                                                <option value={r.id}>{r.name}</option>
                                                for r in recipes
                                            ]}
                                        </select>
                                    </label>
                                    <label class="field">
                                        <span>Servings</span>
                                        <input
                                            name="servings"
                                            inputmode="decimal"
                                            value={servings}
                                            onInput={lambda (e: any) { servings = e.target.value; }}
                                        />
                                    </label>
                                    <div class="field">
                                        <span aria-hidden="true">&nbsp;</span>
                                        <button type="submit" class="btn primary" disabled={adding}>
                                            {"Adding…" if adding else "Add to day"}
                                        </button>
                                    </div>
                                </div>}
                            {<Notice message={add_error} tone="bad" /> if add_error != "" else None}
                        </form>
                        <div class="week no-print" aria-label="This week">
                            {[
                                <div class="day">
                                    <div class="day-name">{dp.day}</div>
                                    {[
                                        <div class="meal">
                                            <div>
                                                <Link to={"/recipe/" + e.recipe_id}>
                                                    {e.recipe_name}
                                                </Link>
                                                <div class="muted small">{qty_text(
                                                        e.servings
                                                    )} {"serving"
                                                        if e.servings == 1.0
                                                        else "servings"} · {money(e.cost)}</div>
                                            </div>
                                            <button
                                                type="button"
                                                class="x"
                                                aria-label={"Take " + e.recipe_name + " off " + dp.day}
                                                title="Take it off"
                                                onClick={lambda { drop(e) }}
                                            >×</button>
                                        </div>
                                        for e in dp.meals
                                    ]}
                                    {<span class="muted small">Nothing planned</span>
                                        if len(dp.meals) == 0
                                        else None}
                                </div>
                                for dp in days
                            ]}
                        </div>
                        <div class="card shopping">
                            <div class="page-head">
                                <div>
                                    <h2>Shopping list</h2>
                                    <p class="muted small">{shop.meals} {"meal"
                                            if shop.meals == 1
                                            else "meals"} this week · {len(
                                            shop.lines
                                        )} {"ingredient"
                                            if len(shop.lines) == 1
                                            else "ingredients"}</p>
                                </div>
                                <div class="stat">
                                    <div class="stat-label">Total cost</div>
                                    <div class="stat-value">{money(shop.total)}</div>
                                </div>
                            </div>
                            {<Empty
                                title="Nothing to buy yet."
                                hint="Plan some meals and their ingredients add up here."
                            />
                                if len(shop.lines) == 0
                                else <div class="table-wrap">
                                    <table class="table">
                                        <thead>
                                            <tr>
                                                <th>Ingredient</th>
                                                <th class="num">Quantity</th>
                                                <th class="num col-price">Price</th>
                                                <th class="num">Cost</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {[
                                                <tr>
                                                    <td><strong>{l.name}</strong> <Chips
                                                            names={l.allergens}
                                                        /></td>
                                                    <td class="num">{qty_text(l.qty)} {l.unit}</td>
                                                    <td class="num muted col-price">{unit_price(
                                                            l.price
                                                        )} / {l.unit}</td>
                                                    <td class="num">{money(l.cost)}</td>
                                                </tr>
                                                for l in shop.lines
                                            ]}
                                        </tbody>
                                        <tfoot>
                                            <tr>
                                                <td>Total</td>
                                                <td></td>
                                                <td class="col-price"></td>
                                                <td class="num">{money(shop.total)}</td>
                                            </tr>
                                        </tfoot>
                                    </table>
                                </div>}
                        </div>
                    </div>
            )}
    </section>;
}
