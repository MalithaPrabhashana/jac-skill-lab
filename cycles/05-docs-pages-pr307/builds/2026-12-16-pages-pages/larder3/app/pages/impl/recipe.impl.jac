impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has pick: str = "";
    has qty: str = "";
    has adding: bool = False;
    has add_error: str = "";
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has saving: bool = False;
    has edit_error: str = "";
    has notice: str = "";
    has sub_allergen: str = "";
    has sub_loading: bool = False;
    has sub_error: str = "";
    has sub_asked: bool = False;
    has culprits: list[str] = [];
    has suggestions: list[Suggestion] = [];

    async def ask {
        if sub_allergen == "" {
            sub_error = "Pick an allergen first.";
            return;
        }
        sub_loading = True;
        sub_error = "";
        suggestions = [];
        try {
            answer = await suggest_substitutes(id, sub_allergen);
            culprits = answer.culprits;
            if answer.ok {
                suggestions = answer.suggestions;
                sub_asked = True;
            } else {
                sub_error = answer.error;
            }
        } except RemoteError as err {
            sub_error = f"Couldn't reach Larder's server: {err.detail}";
        }
        sub_loading = False;
    }

    async def load {
        loading = True;
        load_error = "";
        try {
            found = await recipe_detail(id);
            recipe = found;
            if found is None {
                load_error = "This recipe isn't in your collection.";
            }
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = f"Couldn't load the recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        recipe = None;
        editing = False;
        pick = "";
        qty = "";
        add_error = "";
        notice = "";
        sub_allergen = "";
        sub_error = "";
        sub_asked = False;
        suggestions = [];
        culprits = [];
        await load();
    }

    def start_edit {
        if recipe is not None {
            name = recipe.name;
            servings = str(recipe.servings);
            steps = "\n".join(recipe.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be a whole number of at least 1.";
            return;
        }
        saving = True;
        edit_error = "";
        try {
            out = await update_recipe(id, name, count, steps.split("\n"));
            if out.ok {
                editing = False;
                await load();
            } else {
                edit_error = out.error;
            }
        } except RemoteError as err {
            edit_error = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def add(e: any) {
        e.preventDefault();
        amount_given = parseFloat(qty);
        if pick == "" {
            add_error = "Choose an ingredient or a recipe to add.";
            return;
        }
        if isNaN(amount_given) or amount_given <= 0 {
            add_error = "Enter a quantity greater than 0.";
            return;
        }
        adding = True;
        add_error = "";
        try {
            out = await add_use(id, pick, amount_given);
            if out.ok {
                pick = "";
                qty = "";
                await load();
            } else {
                add_error = out.error;
            }
        } except RemoteError as err {
            add_error = f"Couldn't add it: {err.detail}";
        }
        adding = False;
    }

    async def take_out(target: str) {
        try {
            out = await remove_use(id, target);
            if not out.ok {
                add_error = out.error;
            }
            await load();
        } except RemoteError as err {
            add_error = f"Couldn't remove it: {err.detail}";
        }
    }

    async def drop {
        if recipe is None
            or not window.confirm(
                f"Delete {recipe.name}? It also comes off your week plan. This can't be undone."
            )
        {
            return;
        }
        try {
            out = await delete_recipe(id);
            if out.ok {
                navigate("/recipes");
            } else {
                notice = out.error;
            }
        } except RemoteError as err {
            notice = f"Couldn't delete it: {err.detail}";
        }
    }

    picked_unit = "";
    for i in ingredients {
        if i.id == pick {
            picked_unit = i.unit;
        }
    }
    for r in recipes {
        if r.id == pick {
            picked_unit = "servings";
        }
    }
    others = [r for r in recipes if r.id != id];

    if recipe is None {
        return <div className="stack">
            <Link to="/recipes">← All recipes</Link>
            {<Loading label="Loading recipe…" /> if loading else None}
            <ErrorNote message={load_error} onRetry={load} />
        </div>;
    }

    return <div className="stack">
        <Link to="/recipes">← All recipes</Link>
        {<form className="card stack" onSubmit={save} aria-label="Edit recipe">
            <h2>Edit recipe</h2>
            <div className="grid-2">
                <label className="field">Name<input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Servings it makes<input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps <span className="hint">One step per line.</span><textarea
                    value={steps}
                    rows={8}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            {<div className="notice error" role="alert">{edit_error}</div>
                if edit_error != ""
                else None}
            <div className="row">
                <button type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button
                    type="button"
                    className="ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="page-head">
                <div>
                    <h1>{recipe.name}</h1>
                    <p>Makes {recipe.servings} {"serving"
                            if recipe.servings == 1
                            else "servings"}.</p>
                </div>
                <div className="row">
                    <button
                        className="ghost"
                        onClick={lambda { start_edit(); }}
                    >Edit name, servings and steps</button>
                    <button className="danger" onClick={drop}>Delete</button>
                </div>
            </div>}
        {<div className="notice error" role="alert">{notice}</div> if notice != "" else None}
        <div className="grid-2">
            <section className="card">
                <div className="stat-label">Cost per serving</div>
                <div className="big-number">{money(recipe.cost_per_serving)}</div>
                <div className="muted small-text">{money(
                        recipe.total_cost
                    )} for the whole recipe</div>
            </section>
            <section className="card stack">
                <div className="stat-label">Allergens, at any depth</div>
                {<p className="muted" style={{"margin": 0}}>None of the six tracked allergens.</p>
                    if len(recipe.allergens) == 0
                    else None}
                <ul className="list">
                    {[
                        <li key={a.allergen}>
                            <span className="chip">{a.allergen}</span>
                            {" "}
                            <span className="small-text">
                                {("from " + ", ".join(a.direct)) if len(a.direct) > 0 else ""}
                                {"; " if len(a.direct) > 0 and len(a.recipes) > 0 else ""}
                                {("brought in by " + ", ".join(a.recipes))
                                    if len(a.recipes) > 0
                                    else ""}
                            </span>
                            {<div className="path">
                                {" · ".join([p for p in a.paths if " › " in p])}
                            </div>
                                if len(a.recipes) > 0
                                else None}
                        </li>
                        for a in recipe.allergens
                    ]}
                </ul>
            </section>
        </div>
        {<section className="card stack" aria-label="Substitutes">
            <div className="spread"><h2>Find substitutes with AI</h2></div>
            <div className="row" style={{"alignItems": "flex-end"}}>
                <label className="field" style={{"flex": "1 1 200px"}}>Avoid
                    <select
                        value={sub_allergen}
                        disabled={sub_loading}
                        onChange={lambda (e: any) {
                            sub_allergen = e.target.value;
                            sub_error = "";
                            sub_asked = False;
                            suggestions = [];
                        }}
                    >
                        <option value="">Choose an allergen…</option>
                        {[
                            <option key={a.allergen} value={a.allergen}>{a.allergen}</option>
                            for a in recipe.allergens
                        ]}
                    </select></label>
                <button onClick={ask} disabled={sub_loading or sub_allergen == ""}>
                    {"Asking AI…" if sub_loading else "Suggest substitutes"}
                </button>
            </div>
            {<Loading label={f"AI is finding {sub_allergen}-free substitutes…"} />
                if sub_loading
                else None}
            <ErrorNote message={sub_error} onRetry={ask} />
            {<div className="stack">
                <p
                    className="muted small-text"
                    style={{"margin": 0}}
                >{sub_allergen} comes from: {", ".join(culprits)}</p>
                {[
                    <div key={n} className="suggestion">
                        <div><strong>{s.ingredient}</strong> → <strong>{s.substitute}</strong></div>
                        <div className="muted small-text">{s.reason}</div>
                    </div>
                    for (n, s) in enumerate(suggestions)
                ]}
                {<p className="muted">AI had no suggestions this time. Try again.</p>
                    if len(suggestions) == 0
                    else None}
                <p
                    className="hint"
                    style={{"margin": 0}}
                >Suggestions are AI-generated. Check labels before cooking for someone with an allergy.</p>
            </div>
                if sub_asked and not sub_loading
                else None}
        </section>
            if len(recipe.allergens) > 0
            else None}
        <section className="card stack">
            <h2>Uses</h2>
            {<p
                className="muted"
            >Nothing yet. Add ingredients, or other recipes such as a sauce or a dough.</p>
                if len(recipe.uses) == 0
                else None}
            {<div className="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>What</th>
                            <th className="num">Quantity</th>
                            <th className="num">Cost</th>
                            <th>Allergens</th>
                            <th></th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={u.kind + u.id}>
                                <td>
                                    {<span><Link to={"/recipe/" + u.id}>
                                            <strong>{u.name}</strong>
                                        </Link> <span className="chip plain">recipe</span></span>
                                        if u.kind == "recipe"
                                        else <strong>{u.name}</strong>}
                                </td>
                                <td className="num">{amount(u.qty)} {u.unit}</td>
                                <td className="num">{money(u.cost)}</td>
                                <td><AllergenChips items={u.allergens} none_label="none" /></td>
                                <td className="num">
                                    <button
                                        className="danger small"
                                        onClick={lambda { take_out(u.id) }}
                                        aria-label={"Remove " + u.name}
                                    >Remove</button>
                                </td>
                            </tr>
                            for u in recipe.uses
                        ]}
                    </tbody>
                </table>
            </div>
                if len(recipe.uses) > 0
                else None}
            <form className="stack" onSubmit={add} aria-label="Add to recipe">
                <div className="row" style={{"alignItems": "flex-end"}}>
                    <label className="field" style={{"flex": "2 1 220px"}}>Add
                        <select
                            value={pick}
                            onChange={lambda (e: any) {
                                pick = e.target.value;
                                add_error = "";
                            }}
                        >
                            <option value="">Choose an ingredient or recipe…</option>
                            <optgroup label="Ingredients">
                                {[
                                    <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                    for i in ingredients
                                ]}
                            </optgroup>
                            <optgroup label="Recipes">
                                {[
                                    <option key={r.id} value={r.id}>{r.name} (servings)</option>
                                    for r in others
                                ]}
                            </optgroup>
                        </select></label>
                    <label className="field" style={{"flex": "1 1 120px"}}>Quantity{(
                            " in " + picked_unit
                        )
                            if picked_unit != ""
                            else ""}<input
                            inputMode="decimal"
                            value={qty}
                            placeholder={"2" if picked_unit == "servings" else "100"}
                            onInput={lambda (e: any) { qty = e.target.value; }}
                        /></label>
                    <button type="submit" disabled={adding}>
                        {"Adding…" if adding else "Add"}
                    </button>
                </div>
                {<div className="notice error" role="alert">{add_error}</div>
                    if add_error != ""
                    else None}
                {<p className="hint">Your larder is empty. <Link
                        to="/larder"
                    >Add ingredients</Link> first.</p>
                    if len(ingredients) == 0
                    else None}
            </form>
        </section>
        <div className="grid-2">
            <section className="card">
                <h2>Steps</h2>
                {<ol className="steps">
                    {[<li key={n}>{s}</li> for (n, s) in enumerate(recipe.steps)]}
                </ol>
                    if len(recipe.steps) > 0
                    else <p className="muted">No steps yet. Use "Edit" to write them.</p>}
            </section>
            <section className="card">
                <h2>Used in</h2>
                {<p className="muted">No recipe uses {recipe.name} yet.</p>
                    if len(recipe.used_in) == 0
                    else None}
                <ul className="list">
                    {[
                        <li key={u.id}>
                            <Link to={"/recipe/" + u.id}><strong>{u.name}</strong></Link>
                            {" "}
                            <span className={"chip ok" if u.direct else "chip plain"}>
                                {"directly" if u.direct else "indirectly"}
                            </span>
                            {<div className="path">{u.path}</div> if not u.direct else None}
                        </li>
                        for u in recipe.used_in
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
