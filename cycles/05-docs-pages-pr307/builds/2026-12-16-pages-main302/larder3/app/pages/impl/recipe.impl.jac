impl page(id: str) -> JsxPage {
    has recipe: RecipeView | None = None;
    has loading: bool = True;
    has problem: str = "";
    has actionProblem: str = "";
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has busy: bool = False;
    has ingredientsList: list[IngredientView] = [];
    has recipesList: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has pick: str = "";
    has qty: str = "";
    has qtyEdit: dict[str, str] = {};

    async def load {
        loading = True;
        problem = "";
        try {
            got: RecipeView = await get_recipe(id);
            recipe = got;
            ingredientsList = await list_ingredients();
            recipesList = await list_recipes();
        } except RemoteError as err {
            problem = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        await load();
    }

    def startEdit {
        if recipe is None {
            return;
        }
        name = recipe.name;
        servings = str(recipe.servings);
        steps = "\n".join(recipe.steps);
        actionProblem = "";
        editing = True;
    }

    async def saveDetails(e: any) {
        e.preventDefault();
        count = 0;
        try {
            count = int(servings.strip());
        } except Exception {
            actionProblem = "Servings must be a whole number.";
            return;
        }
        busy = True;
        actionProblem = "";
        try {
            recipe = await save_recipe(id, name, count, steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            actionProblem = err.detail;
        }
        busy = False;
    }

    async def addUse(e: any) {
        e.preventDefault();
        if pick == "" {
            actionProblem = "Pick what the recipe uses.";
            return;
        }
        amountGiven = 0.0;
        try {
            amountGiven = float(qty.strip());
        } except Exception {
            actionProblem = "The quantity must be a number.";
            return;
        }
        busy = True;
        actionProblem = "";
        try {
            if kind == "ingredient" {
                recipe = await use_ingredient(id, pick, amountGiven);
            } else {
                recipe = await use_recipe(id, pick, amountGiven);
            }
            pick = "";
            qty = "";
        } except RemoteError as err {
            actionProblem = err.detail;
        }
        busy = False;
    }

    async def changeQty(u: UseView) {
        text = qtyEdit.get(u.id, "");
        if text == "" {
            return;
        }
        value = 0.0;
        try {
            value = float(text);
        } except Exception {
            actionProblem = "The quantity must be a number.";
            return;
        }
        actionProblem = "";
        try {
            if u.kind == "ingredient" {
                recipe = await use_ingredient(id, u.id, value);
            } else {
                recipe = await use_recipe(id, u.id, value);
            }
            qtyEdit = {k: v for (k, v) in qtyEdit.items() if k != u.id};
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    async def dropUse(u: UseView) {
        actionProblem = "";
        try {
            recipe = await drop_use(id, u.id);
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    async def deleteRecipe {
        if recipe is None or not window.confirm(f"Delete {recipe.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/");
        } except RemoteError as err {
            actionProblem = err.detail;
        }
    }

    if loading and recipe is None {
        return <Loading text="Loading recipe…" />;
    }
    if recipe is None {
        return <div className="stack">
            <Problem message={problem} onRetry={load} />
            <Link to="/">Back to recipes</Link>
        </div>;
    }

    r: RecipeView = recipe;
    usedIds = [u.id for u in r.uses];
    choices = [
        <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
        for i in ingredientsList
        if i.id not in usedIds
    ]
        if kind == "ingredient"
        else [
            <option key={s.id} value={s.id}>{s.name}</option>
            for s in recipesList
            if s.id != r.id and s.id not in usedIds
        ];
    unitLabel = ([i.unit for i in ingredientsList if i.id == pick] + ["amount"])[0]
        if kind == "ingredient"
        else "servings";

    return <div>
        <div className="page-head">
            <div>
                <p className="sub"><Link to="/">Recipes</Link> /</p>
                <h1>{r.name}</h1>
                <p className="sub">Makes {r.servings} serving{"" if r.servings == 1 else "s"}</p>
            </div>
            <div className="row no-print">
                <button onClick={startEdit}>Edit details</button>
                <button className="danger" onClick={deleteRecipe}>Delete</button>
            </div>
        </div>
        <Problem message={problem} onRetry={load} />
        {<div className="notice error" role="alert" style={{"marginBottom": "1rem"}}>
            <span className={"loop" if "loop" in actionProblem else ""}>{actionProblem}</span>
            <button className="small" onClick={lambda { actionProblem = ""; }}>Dismiss</button>
        </div>
            if actionProblem != ""
            else None}
        <div className="grid-3" style={{"marginBottom": "1rem"}}>
            <div className="card">
                <div className="kind">Cost per serving</div>
                <div className="big">{money(r.cost_per_serving)}</div>
            </div>
            <div className="card">
                <div className="kind">Whole recipe</div>
                <div className="big">{money(r.cost_total)}</div>
            </div>
            <div className="card">
                <div className="kind">Allergens</div>
                <div style={{"marginTop": "0.4rem"}}>
                    <Allergens names={[t.allergen for t in r.allergens]} empty="None found" />
                </div>
            </div>
        </div>
        <div className="grid-2">
            <div className="stack">
                {<section className="card">
                    <h2>Edit details</h2>
                    <form className="stack" onSubmit={saveDetails}>
                        <div className="row">
                            <label className="field" style={{"flex": "3"}}>Name<input
                                    value={name}
                                    onInput={lambda (e: any) { name = e.target.value; }}
                                /></label>
                            <label className="field" style={{"flex": "1"}}>Servings<input
                                    value={servings}
                                    inputMode="numeric"
                                    onInput={lambda (e: any) { servings = e.target.value; }}
                                /></label>
                        </div>
                        <label className="field">Steps, one per line<textarea
                                value={steps}
                                onInput={lambda (e: any) { steps = e.target.value; }}
                            /></label>
                        <div className="row">
                            <button type="submit" className="primary" disabled={busy}>
                                {"Saving…" if busy else "Save"}
                            </button>
                            <button
                                type="button"
                                onClick={lambda { editing = False; }}
                            >Cancel</button>
                        </div>
                    </form>
                </section>
                    if editing
                    else None}
                <section className="card">
                    <h2>What it uses</h2>
                    {<p
                        className="empty"
                    >Nothing yet. Add an ingredient or another recipe below.</p>
                        if len(r.uses) == 0
                        else None}
                    {<div className="table-wrap">
                        <table className="list">
                            <thead>
                                <tr>
                                    <th>Item</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th />
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={u.id}>
                                        <td>
                                            <div className="kind">{u.kind}</div>
                                            {<Link to={"/recipe/" + u.id}>
                                                <strong>{u.name}</strong>
                                            </Link>
                                                if u.kind == "recipe"
                                                else <strong>{u.name}</strong>}
                                            <div><Allergens names={u.allergens} /></div>
                                        </td>
                                        <td className="num">
                                            <span
                                                className="row"
                                                style={{"justifyContent": "flex-end", "flexWrap": "nowrap"}}
                                            >
                                                <input
                                                    aria-label={"Quantity of " + u.name}
                                                    style={{"width": "5.5rem", "textAlign": "right"}}
                                                    value={qtyEdit.get(u.id, amount(u.qty))}
                                                    inputMode="decimal"
                                                    onInput={lambda (e: any) { qtyEdit = {**qtyEdit, u.id: e.target.value}; }}
                                                    onBlur={lambda { changeQty(u) }}
                                                    onKeyDown={lambda (e: any) {
                                                        if e.key == "Enter" {
                                                            e.target.blur();
                                                        }
                                                    }}
                                                />
                                                <span className="muted">{u.unit}</span>
                                            </span>
                                        </td>
                                        <td className="num">{money(u.cost)}</td>
                                        <td className="num">
                                            <button
                                                className="small ghost danger"
                                                aria-label={"Remove " + u.name}
                                                onClick={lambda { dropUse(u) }}
                                            >✕</button>
                                        </td>
                                    </tr>
                                    for u in r.uses
                                ]}
                            </tbody>
                        </table>
                    </div>
                        if len(r.uses) > 0
                        else None}
                    <form
                        className="row no-print"
                        style={{"marginTop": "0.9rem", "alignItems": "flex-end"}}
                        onSubmit={addUse}
                    >
                        <label className="field">Add
                            <select
                                value={kind}
                                onChange={lambda (e: any) {
                                    kind = e.target.value;
                                    pick = "";
                                }}
                            >
                                <option value="ingredient">Ingredient</option>
                                <option value="recipe">Recipe</option>
                            </select></label>
                        <label className="field" style={{"flex": "1", "minWidth": "10rem"}}>
                            {"Ingredient" if kind == "ingredient" else "Recipe"}
                            <select
                                value={pick}
                                onChange={lambda (e: any) { pick = e.target.value; }}
                            ><option value="">Choose…</option>{choices}</select>
                        </label>
                        <label className="field" style={{"width": "7rem"}}>
                            {unitLabel}
                            <input
                                value={qty}
                                inputMode="decimal"
                                onInput={lambda (e: any) { qty = e.target.value; }}
                            />
                        </label>
                        <button type="submit" className="primary" disabled={busy}>Add</button>
                    </form>
                    {<p
                        className="muted"
                        style={{"fontSize": "0.85rem", "marginBottom": 0}}
                    >Your larder is empty: <Link to="/larder">add ingredients</Link> first.</p>
                        if kind == "ingredient" and len(ingredientsList) == 0
                        else None}
                </section>
                <section className="card">
                    <h2>Steps</h2>
                    {<ol className="steps">
                        {[<li key={n}>{s}</li> for (n, s) in enumerate(r.steps)]}
                    </ol>
                        if len(r.steps) > 0
                        else <p
                            className="muted"
                            style={{"margin": 0}}
                        >No steps yet. Use "Edit details" to write them.</p>}
                </section>
            </div>
            <div className="stack">
                <section className="card">
                    <h2>Allergens</h2>
                    {<p
                        className="muted"
                        style={{"margin": 0}}
                    >None of the six tracked allergens, at any depth.</p>
                        if len(r.allergens) == 0
                        else None}
                    <ul className="plain">
                        {[
                            <li key={t.allergen}>
                                <div className="spread">
                                    <span className="chip">{t.allergen}</span>
                                    <span className="muted" style={{"fontSize": "0.85rem"}}>
                                        {(
                                            "from its own ingredients"
                                                + (" and " if len(t.recipes) > 0 else "")
                                                if t.direct
                                                else ""
                                        )
                                            + (
                                                "brought in by " + ", ".join(t.recipes)
                                                    if len(t.recipes) > 0
                                                    else ""
                                            )}
                                    </span>
                                </div>
                                <ul
                                    style={{"margin": "0.3rem 0 0", "paddingLeft": "1.1rem", "fontSize": "0.85rem"}}
                                    className="muted"
                                >{[<li key={p}>{p}</li> for p in t.paths]}</ul>
                            </li>
                            for t in r.allergens
                        ]}
                    </ul>
                </section>
                <Substitutes
                    key={r.id + ":" + ",".join([t.allergen for t in r.allergens])}
                    recipeId={r.id}
                    present={[t.allergen for t in r.allergens]}
                />
                <section className="card">
                    <h2>Used in</h2>
                    {<p className="muted" style={{"margin": 0}}>No recipe uses {r.name}.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="plain">
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                <span className="muted" style={{"fontSize": "0.85rem"}}>
                                    {" · directly"
                                        if u.through == ""
                                        else " · through " + u.through}
                                </span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                </section>
            </div>
        </div>
    </div>;
}
