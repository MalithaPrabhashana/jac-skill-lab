impl page -> JsxPage {
    has meals: list[MealView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "0";
    has recipe: str = "";
    has servings: str = "";
    has adding: bool = False;
    has problem: str = "";

    async def load {
        load_error = "";
        try {
            got: list[MealView] = await list_meals();
            meals = got;
            recs: list[RecipeSummary] = await list_recipes();
            recipes = recs;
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
        if recipe == "" {
            problem = "Pick a recipe.";
            return;
        }
        count = parseInt(servings);
        if servings.strip() == "" {
            count = ([r.servings for r in recipes if r.id == recipe] + [1])[0];
        }
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        adding = True;
        problem = "";
        try {
            done: Outcome = await add_meal(parseInt(day), recipe, count);
            if done.ok {
                servings = "";
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def change(m: MealView, text: str) {
        count = parseInt(text);
        if isNaN(count) or count < 1 or count == m.servings {
            return;
        }
        try {
            done: Outcome = await set_meal_servings(m.id, count);
            if not done.ok {
                window.alert(done.error);
            }
            await load();
        } except RemoteError as err {
            window.alert(f"Couldn't change it: {err.detail}");
        }
    }

    async def drop(m: MealView) {
        try {
            done: Outcome = await remove_meal(m.id);
            if not done.ok {
                window.alert(done.error);
            }
            await load();
        } except RemoteError as err {
            window.alert(f"Couldn't remove it: {err.detail}");
        }
    }

    total = sum([m.cost for m in meals]);
    servings_total = sum([m.servings for m in meals]);
    return <section className="page">
        <div className="row between wrap">
            <div className="page-head">
                <h1>Week plan</h1>
                <p className="muted">Put recipes on days, with how many servings you'll cook.</p>
            </div>
            <div className="stats">
                <div className="stat">
                    <span className="muted small">Meals</span>
                    <span className="stat-value">{len(meals)}</span>
                </div>
                <div className="stat">
                    <span className="muted small">Servings</span>
                    <span className="stat-value">{servings_total}</span>
                </div>
                <div className="stat">
                    <span className="muted small">Week's cost</span>
                    <span className="stat-value">{money(total)}</span>
                </div>
                <Link
                    to="/shopping"
                    className="btn primary"
                    style={{"alignSelf": "center"}}
                >Shopping list →</Link>
            </div>
        </div>
        <form className="card row wrap" onSubmit={add}>
            <label className="field">Day
                <select value={day} onChange={lambda (e: any) { day = e.target.value; }}>
                    {[<option key={d} value={str(i)}>{d}</option> for (i, d) in enumerate(DAYS)]}
                </select></label>
            <label className="field grow">Recipe
                <select value={recipe} onChange={lambda (e: any) { recipe = e.target.value; }}>
                    <option value="">Choose…</option>
                    {[
                        <option key={r.id} value={r.id}>{r.name} (makes {r.servings})</option>
                        for r in recipes
                    ]}
                </select></label>
            <label className="field">Servings
                <input
                    type="number"
                    min="1"
                    value={servings}
                    placeholder={([str(r.servings) for r in recipes if r.id == recipe] + [""])[0]}
                    onInput={lambda (e: any) { servings = e.target.value; }}
                /></label>
            <button type="submit" className="btn primary" disabled={adding}>
                {"Adding…" if adding else "Add to plan"}
            </button>
            {<div className="error-box" role="alert" style={{"width": "100%"}}>{problem}</div>
                if problem != ""
                else None}
        </form>
        {<p className="hint">No recipes yet. <Link
                to="/recipes"
            >Create one</Link> to plan your week.</p>
            if not loading and len(recipes) == 0
            else None}
        {<Spinner label="Loading your week…" />
            if loading
            else (
                <ErrorBox message={load_error} onRetry={load} />
                    if load_error != ""
                    else <div className="week">
                        {[
                            <div key={d} className="card day">
                                <h3>{d}</h3>
                                {<span className="muted small">Nothing planned</span>
                                    if len([m for m in meals if m.day == i]) == 0
                                    else None}
                                {[
                                    <div key={m.id} className="meal">
                                        <Link to={"/recipe/" + m.recipe_id} className="strong">
                                            {m.recipe_name}
                                        </Link>
                                        <div className="row center" style={{"gap": "6px"}}>
                                            <input
                                                type="number"
                                                min="1"
                                                aria-label={"Servings of " + m.recipe_name + " on " + d}
                                                key={m.id + str(m.servings)}
                                                defaultValue={str(m.servings)}
                                                onBlur={lambda (e: any) { change(m, e.target.value) }}
                                                onKeyDown={lambda (e: any) { e.target.blur() if e.key == "Enter" else None }}
                                            />
                                            <span className="muted small">servings · {money(
                                                    m.cost
                                                )}</span>
                                        </div>
                                        <AllergenChips allergens={m.allergens} />
                                        <button
                                            className="btn small danger"
                                            onClick={lambda { drop(m) }}
                                        >Remove</button>
                                    </div>
                                    for m in meals
                                    if m.day == i
                                ]}
                            </div>
                            for (i, d) in enumerate(DAYS)
                        ]}
                    </div>
            )}
    </section>;
}
