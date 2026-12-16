impl page -> JsxPage {
    has plan: list[PlanItem] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has load_error: str = "";
    has day: str = "Monday";
    has pick: str = "";
    has servings: str = "2";
    has problem: str = "";
    has busy: bool = False;

    async def load {
        load_error = "";
        try {
            plan = await list_plan();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = "Couldn't load your plan: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        problem = "";
        amount = parseFloat(servings);
        if pick == "" {
            problem = "Pick a recipe.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            problem = "Enter servings above 0.";
            return;
        }
        busy = True;
        try {
            done: Saved = await add_to_plan(day, pick, amount);
            if done.ok {
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = "Couldn't add: " + err.detail;
        }
        busy = False;
    }

    async def drop(id: str) {
        problem = "";
        try {
            await remove_from_plan(id);
            await load();
        } except RemoteError as err {
            problem = "Couldn't remove: " + err.detail;
        }
    }

    async def change(id: str, raw: str) {
        amount = parseFloat(raw);
        if isNaN(amount) or amount <= 0 {
            return;
        }
        try {
            done: Saved = await set_plan_servings(id, amount);
            if done.ok {
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = "Couldn't change: " + err.detail;
        }
    }

    async def clear {
        if not window.confirm("Clear every meal from this week's plan?") {
            return;
        }
        try {
            await clear_plan();
            await load();
        } except RemoteError as err {
            problem = "Couldn't clear: " + err.detail;
        }
    }

    week_cost = sum([p.cost for p in plan]);

    if loading {
        return <Loading text="Loading your week…" />;
    }
    return <div>
        <div className="page-head">
            <div>
                <h1>Week plan</h1>
                <p>{len(plan)} meal{"" if len(plan) == 1 else "s"} planned · {money(
                        week_cost
                    )} for the week</p>
            </div>
            <div className="row">
                <Link to="/shopping">
                    <button type="button" className="primary">Shopping list</button>
                </Link>
                {<button type="button" onClick={clear}>Clear week</button>
                    if len(plan) > 0
                    else None}
            </div>
        </div>
        {<ErrorNote text={load_error} on_retry={load} /> if load_error != "" else None}
        <section className="card" aria-labelledby="add-meal">
            <h2 id="add-meal">Add a meal</h2>
            {<p className="muted">You have no recipes yet. <Link to="/">Make one</Link> first.</p>
                if len(recipes) == 0
                else None}
            <form onSubmit={add}>
                <div className="row">
                    <div className="field">
                        <label htmlFor="p-day">Day</label>
                        <select
                            id="p-day"
                            value={day}
                            onChange={lambda (e: any) { day = e.target.value; }}
                        >{[<option key={d} value={d}>{d}</option> for d in WEEK]}</select>
                    </div>
                    <div className="field" style={{"flex": "3 1 200px"}}>
                        <label htmlFor="p-recipe">Recipe</label>
                        <select
                            id="p-recipe"
                            value={pick}
                            onChange={lambda (e: any) { pick = e.target.value; }}
                        >
                            <option value="">Choose…</option>
                            {[
                                <option key={r.id} value={r.id}>{r.name} ({money(
                                        r.cost_per_serving
                                    )}/serving)</option>
                                for r in recipes
                            ]}
                        </select>
                    </div>
                    <div className="field">
                        <label htmlFor="p-serv">Servings</label>
                        <input
                            id="p-serv"
                            inputMode="decimal"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </div>
                    <div className="field" style={{"flex": "0 0 auto"}}>
                        <button type="submit" className="primary" disabled={busy}>Add</button>
                    </div>
                </div>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
            </form>
        </section>
        <div className="week">
            {[
                <section key={d} className="card day" aria-label={d}>
                    <h3>
                        <span>{d}</span>
                        <span className="muted small-text">
                            {money(sum([p.cost for p in plan if p.day == d]))}
                        </span>
                    </h3>
                    {<p className="muted small-text">Nothing planned.</p>
                        if len([p for p in plan if p.day == d]) == 0
                        else None}
                    {[
                        <div key={p.id} className="plan-item">
                            <div>
                                <Link to={"/recipe/" + p.recipe_id}>{p.recipe_name}</Link>
                                <div
                                    className="row small-text"
                                    style={{"gap": "0.3rem", "alignItems": "center", "flexWrap": "nowrap"}}
                                >
                                    <label
                                        htmlFor={"serv-" + p.id}
                                        className="sr-only"
                                    >Servings of {p.recipe_name}</label>
                                    <input
                                        id={"serv-" + p.id}
                                        inputMode="decimal"
                                        style={{"width": "4rem", "padding": "0.15rem 0.35rem"}}
                                        defaultValue={f"{p.servings:g}"}
                                        onBlur={lambda (e: any) { change(p.id, e.target.value) }}
                                    />
                                    <span className="muted">servings · {money(p.cost)}</span>
                                </div>
                            </div>
                            <button
                                type="button"
                                className="link danger small"
                                aria-label={"Remove " + p.recipe_name + " from " + d}
                                onClick={lambda { drop(p.id) }}
                            >✕</button>
                        </div>
                        for p in plan
                        if p.day == d
                    ]}
                </section>
                for d in WEEK
            ]}
        </div>
    </div>;
}
