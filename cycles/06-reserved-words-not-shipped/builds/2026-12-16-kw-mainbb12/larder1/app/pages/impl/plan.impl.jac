impl MealCard(
    m: PlanItem,
    onServings: Callable[[PlanItem, int], Coroutine[any, any, None]],
    onRemove: Callable[[PlanItem], Coroutine[any, any, None]],
) -> JsxElement {
    return <div class="meal">
        <div class="title"><Link to={"/recipe/" + m.recipe_id}>{m.recipe_name}</Link></div>
        <div class="row between">
            <div class="row center">
                <button
                    class="btn small ghost"
                    aria-label={"Fewer servings of " + m.recipe_name}
                    disabled={m.servings <= 1}
                    onClick={lambda { onServings(m, m.servings - 1) }}
                >−</button>
                <span class="small">{m.servings} {"serving"
                        if m.servings == 1
                        else "servings"}</span>
                <button
                    class="btn small ghost"
                    aria-label={"More servings of " + m.recipe_name}
                    onClick={lambda { onServings(m, m.servings + 1) }}
                >+</button>
            </div>
            <span class="small muted">{money(m.cost)}</span>
        </div>
        <div class="row between">
            <div class="chips">{[<span class="chip">{a}</span> for a in m.allergens]}</div>
            <button
                class="btn small ghost danger"
                onClick={lambda { onRemove(m) }}
                aria-label={"Remove " + m.recipe_name + " from " + m.day}
            >Remove</button>
        </div>
    </div>;
}

impl page -> JsxPage {
    has meals: list[PlanItem] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has error: str = "";
    has day: str = "Monday";
    has recipe_id: str = "";
    has servings: str = "2";
    has problem: str = "";
    has busy: bool = False;

    total = sum([m.cost for m in meals]);
    portions = sum([m.servings for m in meals]);

    async def load {
        loading = True;
        error = "";
        try {
            meals = await list_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            error = "Couldn't load your week plan: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        problem = "";
        count = parseInt(servings);
        if recipe_id == "" {
            problem = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of 1 or more.";
            return;
        }
        busy = True;
        try {
            meals = await plan_recipe(day, recipe_id, count);
            recipe_id = "";
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    async def change_servings(m: PlanItem, count: int) {
        problem = "";
        try {
            meals = await set_plan_servings(m.id, count);
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def remove_meal(m: PlanItem) {
        problem = "";
        try {
            meals = await unplan(m.id);
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    async def clear_all {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            meals = await clear_plan();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    return <div class="page">
        <div class="page-head row between">
            <div>
                <h1>Week plan</h1>
                <p
                    class="muted"
                >Put recipes on the days you'll cook them. The shopping list follows.</p>
            </div>
            <div class="row center">
                <Link to="/shopping" class="btn primary">Shopping list</Link>
                {<button class="btn ghost danger" onClick={clear_all}>Clear week</button>
                    if len(meals) > 0
                    else None}
            </div>
        </div>
        <form class="card" onSubmit={add}>
            <div class="row">
                <label class="field">
                    <span>Day</span>
                    <select
                        name="plan-day"
                        value={day}
                        onChange={lambda (e: any) { day = e.target.value; }}
                    >{[<option value={d}>{d}</option> for d in DAYS]}</select>
                </label>
                <label class="field grow">
                    <span>Recipe</span>
                    <select
                        name="plan-recipe"
                        value={recipe_id}
                        onChange={lambda (e: any) { recipe_id = e.target.value; }}
                    >
                        <option value="">Choose…</option>
                        {[<option value={r.id}>{r.name}</option> for r in recipes]}
                    </select>
                </label>
                <label class="field">
                    <span>Servings</span>
                    <input
                        name="plan-servings"
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    />
                </label>
                <button class="btn primary" type="submit" disabled={busy}>
                    {"Adding…" if busy else "Add to plan"}
                </button>
            </div>
            {<p class="hint">You have no recipes yet. <Link
                    to="/recipes"
                >Create one</Link> first.</p>
                if not loading and len(recipes) == 0
                else None}
            {<ErrorNote message={problem} /> if problem != "" else None}
        </form>
        {<ErrorNote message={error} onRetry={load} /> if error != "" else None}
        {<Spinner label="Loading your week" /> if loading else None}
        <div class="stats" style="margin: 1.25rem 0">
            <div class="stat">
                <div class="label">Meals planned</div>
                <div class="value">{len(meals)}</div>
            </div>
            <div class="stat">
                <div class="label">Servings</div>
                <div class="value">{portions}</div>
            </div>
            <div class="stat">
                <div class="label">Week's cost</div>
                <div class="value" data-test="week-cost">{money(total)}</div>
            </div>
        </div>
        <div class="week">
            {[
                <DayCard d={d} meals={meals} onServings={change_servings} onRemove={remove_meal} />
                for d in DAYS
            ]}
        </div>
    </div>;
}

impl DayCard(
    d: str,
    meals: list[PlanItem],
    onServings: Callable[[PlanItem, int], Coroutine[any, any, None]],
    onRemove: Callable[[PlanItem], Coroutine[any, any, None]],
) -> JsxElement {
    mine = [m for m in meals if m.day == d];
    return <section class="card day">
        <h3>
            <span>{d}</span>
            <span class="small muted">{money(sum([m.cost for m in mine]))}</span>
        </h3>
        {[<MealCard m={m} onServings={onServings} onRemove={onRemove} /> for m in mine]}
        {<p class="small muted">Nothing planned.</p> if len(mine) == 0 else None}
    </section>;
}
