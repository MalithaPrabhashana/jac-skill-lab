impl page -> JsxPage {
    has meals: list[MealView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has adding_day: int = -1;
    has pick: str = "";
    has portions: str = "2";
    has busy: bool = False;
    has action_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            meals = await get_plan();
            recipes = await list_recipes();
        } except RemoteError as e {
            load_error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def open_add(day: int) {
        adding_day = day;
        pick = "";
        portions = "2";
        action_error = "";
    }

    async def add(e: any) {
        e.preventDefault();
        count: int = parseInt(portions);
        if pick == "" {
            action_error = "Pick a recipe.";
            return;
        }
        if isNaN(count) or count < 1 {
            action_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        busy = True;
        action_error = "";
        try {
            meals = await add_meal(adding_day, pick, count);
            adding_day = -1;
        } except RemoteError as err {
            action_error = problem(err);
        }
        busy = False;
    }

    async def change(m: MealView, step: int) {
        if m.servings + step < 1 {
            return;
        }
        busy = True;
        action_error = "";
        try {
            meals = await update_meal(m.id, m.servings + step);
        } except RemoteError as err {
            action_error = problem(err);
        }
        busy = False;
    }

    async def drop(m: MealView) {
        busy = True;
        action_error = "";
        try {
            meals = await remove_meal(m.id);
        } except RemoteError as err {
            action_error = problem(err);
        }
        busy = False;
    }

    async def clear {
        if not window.confirm("Take every meal off this week's plan?") {
            return;
        }
        busy = True;
        try {
            meals = await clear_plan();
        } except RemoteError as err {
            action_error = problem(err);
        }
        busy = False;
    }

    week_cost = sum([m.cost for m in meals]);
    week_servings = sum([m.servings for m in meals]);

    return <div className="stack-lg">
        <div className="page-head">
            <div>
                <h1>This week</h1>
                <p className="muted">Put recipes on days, with how many servings you'll cook.</p>
            </div>
            <div className="row">
                <div className="stat" style={{"textAlign": "right"}}>
                    <span className="stat-num">{money(week_cost)}</span>
                    <span className="muted hint">{len(meals)} meal{(
                            "" if len(meals) == 1 else "s"
                        )}, {week_servings} serving{("" if week_servings == 1 else "s")}</span>
                </div>
                <Link to="/shopping" className="btn primary">🛒 Shopping list</Link>
                {<button className="btn ghost" onClick={clear} disabled={busy}>Clear week</button>
                    if len(meals) > 0
                    else None}
            </div>
        </div>
        <ErrorBox message={load_error} onRetry={load} />
        {<div className="alert" role="alert">{action_error}</div>
            if action_error != "" and adding_day < 0
            else None}
        {<p className="note">You have no recipes yet. <Link to="/recipes">Make one</Link> or <Link
                to="/import"
            >import one</Link> to plan the week.</p>
            if not loading and load_error == "" and len(recipes) == 0
            else None}
        {<Spinner />
            if loading and len(meals) == 0 and load_error == ""
            else <div className="week">
                {[
                    <section key={DAY_NAMES[day]} className="card day">
                        <h3>{DAY_NAMES[day]}</h3>
                        {[
                            <div key={m.id} className="meal">
                                <Link to={"/recipe/" + m.recipe_id}>{m.recipe_name}</Link>
                                <Chips names={m.allergens} />
                                <div className="row">
                                    <div className="row" style={{"gap": "0.25rem"}}>
                                        <button
                                            className="btn small ghost"
                                            aria-label="Fewer servings"
                                            disabled={busy or m.servings <= 1}
                                            onClick={lambda { change(m, -1) }}
                                        >−</button>
                                        <span>{m.servings} serv.</span>
                                        <button
                                            className="btn small ghost"
                                            aria-label="More servings"
                                            disabled={busy}
                                            onClick={lambda { change(m, 1) }}
                                        >+</button>
                                    </div>
                                    <span className="muted">{money(m.cost)}</span>
                                </div>
                                <button
                                    className="btn small danger"
                                    disabled={busy}
                                    onClick={lambda { drop(m) }}
                                >Remove</button>
                            </div>
                            for m in meals
                            if m.day == day
                        ]}
                        {<form className="stack" style={{"gap": "0.4rem"}} onSubmit={add}>
                            <select
                                value={pick}
                                aria-label="Recipe"
                                onChange={lambda (e: any) { pick = e.target.value; }}
                            >
                                <option value="">Recipe…</option>
                                {[
                                    <option key={r.id} value={r.id}>{r.name}</option>
                                    for r in recipes
                                ]}
                            </select>
                            <input
                                type="number"
                                min="1"
                                step="1"
                                value={portions}
                                aria-label="Servings"
                                onInput={lambda (e: any) { portions = e.target.value; }}
                            />
                            {<div className="alert" role="alert">{action_error}</div>
                                if action_error != ""
                                else None}
                            <div className="row">
                                <button
                                    className="btn small primary"
                                    type="submit"
                                    disabled={busy}
                                >Add</button>
                                <button
                                    className="btn small ghost"
                                    type="button"
                                    onClick={lambda { adding_day = -1; }}
                                >Cancel</button>
                            </div>
                        </form>
                            if adding_day == day
                            else <button
                                className="btn small ghost add-meal"
                                disabled={len(recipes) == 0}
                                onClick={lambda { open_add(day); }}
                            >+ Add a recipe</button>}
                    </section>
                    for day in range(7)
                ]}
            </div>}
    </div>;
}
