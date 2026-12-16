impl page -> JsxPage {
    has week: WeekView = WeekView();
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "Monday";
    has recipe_id: str = "";
    has servings: str = "2";
    has adding: bool = False;
    has add_error: str = "";
    has change_error: str = "";

    shop = week.shopping;
    meals = len(week.entries);
    week_cost = sum([e.cost for e in week.entries]);

    async def load {
        loading = True;
        load_error = "";
        try {
            week = await week_plan();
        } except RemoteError as err {
            load_error = err.detail or "Couldn't load your week plan.";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        add_error = "";
        count = parseInt(servings);
        if recipe_id == "" {
            add_error = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count < 1 {
            add_error = "Servings must be 1 or more.";
            return;
        }
        adding = True;
        try {
            week = await plan_recipe(day, recipe_id, count);
            recipe_id = "";
        } except RemoteError as err {
            add_error = err.detail or "Couldn't add that to the plan.";
        }
        adding = False;
    }

    async def resize(slot: PlanEntry, step: int) {
        change_error = "";
        if slot.servings + step < 1 {
            return;
        }
        try {
            week = await set_plan_servings(slot.id, slot.servings + step);
        } except RemoteError as err {
            change_error = err.detail or "Couldn't change the servings.";
        }
    }

    async def take_off(slot: PlanEntry) {
        change_error = "";
        try {
            week = await unplan(slot.id);
        } except RemoteError as err {
            change_error = err.detail or "Couldn't remove that meal.";
        }
    }

    async def clear_all {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        change_error = "";
        try {
            week = await clear_week();
        } except RemoteError as err {
            change_error = err.detail or "Couldn't clear the plan.";
        }
    }

    def pick_day(d: str) {
        day = d;
        document.getElementById("plan-recipe").focus();
    }

    def meal(slot: PlanEntry) -> JsxElement {
        return <li key={slot.id} className="meal">
            <div className="grow">
                <Link to={"/recipe/" + slot.recipe_id}>{slot.recipe_name}</Link>
                <div className="stepper small">
                    <button
                        type="button"
                        className="btn small"
                        aria-label={"One serving fewer of " + slot.recipe_name}
                        onClick={lambda { resize(slot, -1) }}
                        disabled={slot.servings <= 1}
                    >−</button>
                    <span>{slot.servings} {"serving" if slot.servings == 1 else "servings"}</span>
                    <button
                        type="button"
                        className="btn small"
                        aria-label={"One serving more of " + slot.recipe_name}
                        onClick={lambda { resize(slot, 1) }}
                    >+</button>
                    <span className="muted meal-cost">{money(slot.cost)}</span>
                </div>
            </div>
            <button
                type="button"
                className="x"
                aria-label={"Take " + slot.recipe_name + " off " + slot.day}
                onClick={lambda { take_off(slot) }}
            >×</button>
        </li>;
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p
                    className="muted"
                >Put recipes on days, then shop from one list with every used recipe expanded.</p>
            </div>
            <div className="actions">
                {<button
                    type="button"
                    className="btn"
                    onClick={lambda { window.print(); }}
                >Print list</button>
                    if len(shop.lines) > 0
                    else None}
                {<button
                    type="button"
                    className="btn danger"
                    onClick={clear_all}
                >Clear week</button>
                    if meals > 0
                    else None}
            </div>
        </div>
        {<Loading label="Loading your week…" />
            if loading and len(week.recipes) == 0 and meals == 0
            else None}
        {<Problem message={load_error} retry={load} /> if load_error != "" else None}
        <form className="card stack no-print" onSubmit={add} aria-label="Add a meal">
            <div className="plan-form">
                <label className="field">
                    <span>Day</span>
                    <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                        {[<option key={d} value={d}>{d}</option> for d in DAYS]}
                    </select>
                </label>
                <label className="field">
                    <span>Recipe</span>
                    <select
                        id="plan-recipe"
                        value={recipe_id}
                        onChange={lambda (e: any) { recipe_id = e.target.value; }}
                    >
                        <option value="">Choose…</option>
                        {[<option key={r.id} value={r.id}>{r.name}</option> for r in week.recipes]}
                    </select>
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        type="number"
                        min="1"
                        step="1"
                        inputMode="numeric"
                        value={servings}
                        onChange={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <button type="submit" className="btn primary" disabled={adding}>
                    {"Adding…" if adding else "Add to plan"}
                </button>
            </div>
            {<p className="muted small">You have no recipes yet. <Link
                    to="/"
                >Create one</Link> or <Link to="/paste">paste one</Link> first.</p>
                if not loading and len(week.recipes) == 0
                else None}
            {<div className="state problem" role="alert">
                <span className="problem-text">{add_error}</span>
            </div>
                if add_error != ""
                else None}
        </form>
        {<div className="state problem" role="alert">
            <span className="problem-text">{change_error}</span>
        </div>
            if change_error != ""
            else None}
        <div className="week no-print">
            {[
                <div key={d} className="card day">
                    <h3>{d}</h3>
                    {<ul className="meals">{[meal(e) for e in week.entries if e.day == d]}</ul>
                        if len([e for e in week.entries if e.day == d]) > 0
                        else <span className="empty-day">Nothing planned</span>}
                    <button
                        type="button"
                        className="btn ghost small add-day"
                        onClick={lambda { pick_day(d); }}
                    >+ Add</button>
                </div>
                for d in DAYS
            ]}
        </div>
        <div className="card stack print-area">
            <div className="page-head">
                <div>
                    <h2>Shopping list</h2>
                    <p className="muted small">{meals} {"meal"
                            if meals == 1
                            else "meals"} this week · {money(week_cost)} in all</p>
                </div>
                <div className="total">{money(shop.total)}</div>
            </div>
            {<Empty>
                <p
                >Add meals to the plan and the ingredients they need show up here, added up across every recipe and sub-recipe.</p>
            </Empty>
                if len(shop.lines) == 0
                else None}
            {<table className="shop">
                <thead>
                    <tr>
                        <th>Ingredient</th>
                        <th className="num">Quantity</th>
                        <th className="num price-col">Price</th>
                        <th className="num">Cost</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={l.id}>
                            <td>{l.name}</td>
                            <td className="num">{measure(l.qty, l.unit)}</td>
                            <td className="num muted price-col">{unit_price(l.price)}/{l.unit}</td>
                            <td className="num">{money(l.cost)}</td>
                        </tr>
                        for l in shop.lines
                    ]}
                </tbody>
                <tfoot>
                    <tr>
                        <td colSpan={2}>Total</td>
                        <td className="price-col"></td>
                        <td className="num">{money(shop.total)}</td>
                    </tr>
                </tfoot>
            </table>
                if len(shop.lines) > 0
                else None}
            {<p className="muted small">Not priced yet, so counted as free: {", ".join(
                    shop.unpriced
                )}. Set their prices in the <Link to="/larder">larder</Link>.</p>
                if len(shop.unpriced) > 0
                else None}
        </div>
    </section>;
}
