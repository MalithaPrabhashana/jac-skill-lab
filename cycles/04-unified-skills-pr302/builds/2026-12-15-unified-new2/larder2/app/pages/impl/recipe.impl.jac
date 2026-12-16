impl Source(s: AllergenSource) -> JsxElement {
    if len(s.path) == 0 {
        return <li><strong>{s.ingredient}</strong> <span
                className="muted"
            >used directly</span></li>;
    }
    return <li>
        <span className="muted">via </span>
        <strong>{s.path[0]}</strong>
        {<span className="muted"> → {" → ".join(s.path[1:])}</span> if len(s.path) > 1 else None}
        <span className="muted">: </span>
        {s.ingredient}
    </li>;
}

impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has loading: bool = True;
    has problem: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has quantity: str = "";
    has use_error: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has edit_name: str = "";
    has edit_servings: str = "";
    has edit_steps: str = "";
    has edit_error: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            found: RecipeDetail | None = await recipe_detail(id);
            recipe = found;
            missing = found is None;
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = "Couldn't load this recipe: " + err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        target = "";
        quantity = "";
        use_error = "";
        await load();
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_error = "";
        if target == "" {
            use_error = "Pick what the recipe uses.";
            return;
        }
        q = parseFloat(quantity);
        if isNaN(q) or q <= 0 {
            use_error = "Enter a quantity above 0.";
            return;
        }
        adding = True;
        try {
            out: Outcome = await set_use(id, kind, target, float(q));
            if out.ok {
                target = "";
                quantity = "";
                await load();
            } else {
                use_error = out.error;
            }
        } except RemoteError as err {
            use_error = "Couldn't save: " + err.detail;
        }
        adding = False;
    }

    def change_use(u: UseView) {
        kind = u.kind;
        target = u.id;
        quantity = str(u.quantity);
        use_error = "";
    }

    async def drop_use(u: UseView) {
        try {
            await remove_use(id, u.kind, u.id);
            await load();
        } except RemoteError as err {
            problem = "Couldn't remove it: " + err.detail;
        }
    }

    def start_edit {
        if recipe is not None {
            edit_name = recipe.name;
            edit_servings = str(recipe.servings);
            edit_steps = "\n".join(recipe.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parseInt(edit_servings);
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        try {
            out: Outcome = await update_recipe(id, edit_name, int(count), edit_steps.split("\n"));
            if out.ok {
                editing = False;
                await load();
            } else {
                edit_error = out.error;
            }
        } except RemoteError as err {
            edit_error = "Couldn't save: " + err.detail;
        }
    }

    async def drop_recipe {
        if recipe is None or not window.confirm(f"Delete {recipe.name}?") {
            return;
        }
        try {
            out: Outcome = await delete_recipe(id);
            if out.ok {
                navigate("/");
            } else {
                problem = out.error;
            }
        } except RemoteError as err {
            problem = "Couldn't delete it: " + err.detail;
        }
    }

    if recipe is None {
        return <section className="page">
            <Link to="/" className="back">← Recipes</Link>
            <Problem text={problem} retry={load} />
            {<Spinner label="Loading the recipe…" /> if loading else None}
            {<p className="empty">This recipe doesn't exist, or it isn't yours.</p>
                if missing and not loading
                else None}
        </section>;
    }

    r: RecipeDetail = recipe;
    choices_ing = [i for i in ingredients];
    choices_rec = [x for x in recipes if x.id != id];
    picked_units = [i.unit for i in ingredients if i.id == target];
    unit_label = "servings"
        if kind == "recipe"
        else (picked_units[0] if len(picked_units) > 0 else "in its unit");

    return <section className="page">
        <Link to="/" className="back">← Recipes</Link>
        <Problem text={problem} retry={load} />
        {<form className="card stack" onSubmit={save_edit}>
            <h2>Change recipe</h2>
            <div className="row">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="edit-name"
                        value={edit_name}
                        onInput={lambda (e: any) { edit_name = e.target.value; }}
                    />
                </label>
                <label className="field narrow">
                    <span>Servings</span>
                    <input
                        name="edit-servings"
                        type="number"
                        min="1"
                        value={edit_servings}
                        onInput={lambda (e: any) { edit_servings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps, one per line</span>
                <textarea
                    name="edit-steps"
                    rows={6}
                    value={edit_steps}
                    onInput={lambda (e: any) { edit_steps = e.target.value; }}
                ></textarea>
            </label>
            {<p className="error" role="alert">{edit_error}</p> if edit_error != "" else None}
            <div className="row end">
                <button
                    type="button"
                    className="secondary"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
                <button type="submit" className="primary">Save</button>
            </div>
        </form>
            if editing
            else <div className="page-head">
                <div>
                    <h1>{r.name}</h1>
                    <p className="muted">
                    Makes {r.servings} serving{"" if r.servings == 1 else "s"} · {money(
                            r.total_cost
                        )} in all
                </p>
                </div>
                <div className="row tight">
                    <button className="secondary" onClick={start_edit}>Edit</button>
                    <button className="ghost danger" onClick={drop_recipe}>Delete</button>
                </div>
            </div>}
        <div className="stats">
            <div className="stat card">
                <span className="muted small">Cost per serving</span>
                <strong className="big">{money(r.cost_per_serving)}</strong>
            </div>
            <div className="stat card">
                <span className="muted small">Allergens</span>
                <Chips items={[a.allergen for a in r.allergens]} empty="None" />
            </div>
            <div className="stat card">
                <span className="muted small">Used in</span>
                <strong className="big">{len(r.used_in)} recipe{""
                        if len(r.used_in) == 1
                        else "s"}</strong>
            </div>
        </div>
        <div className="grid-2">
            <div className="card">
                <h2>What it uses</h2>
                {<p className="empty">Nothing yet. Add an ingredient or another recipe below.</p>
                    if len(r.uses) == 0
                    else None}
                {<div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Item</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={u.kind + u.id}>
                                    <td>
                                        {<Link to={"/recipe/" + u.id}>{u.name}</Link>
                                            if u.kind == "recipe"
                                            else <span>{u.name}</span>}
                                        {<span className="tag">recipe</span>
                                            if u.kind == "recipe"
                                            else None}
                                        <div><Chips items={u.allergens} /></div>
                                    </td>
                                    <td className="num">{amount(u.quantity)} {u.unit}</td>
                                    <td className="num">{money(u.cost)}</td>
                                    <td className="num">
                                        <div className="row tight end">
                                            <button
                                                className="ghost small"
                                                onClick={lambda { change_use(u); }}
                                            >Change</button>
                                            <button
                                                className="ghost small danger"
                                                onClick={lambda { drop_use(u) }}
                                            >Remove</button>
                                        </div>
                                    </td>
                                </tr>
                                for u in r.uses
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td>Total</td>
                                <td></td>
                                <td className="num">{money(r.total_cost)}</td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
                    if len(r.uses) > 0
                    else None}
                <form className="stack add-use" onSubmit={add_use}>
                    <h3>Add or change an item</h3>
                    <div className="row">
                        <label className="field narrow">
                            <span>Kind</span>
                            <select
                                name="use-kind"
                                value={kind}
                                onChange={lambda (e: any) {
                                    kind = e.target.value;
                                    target = "";
                                }}
                            >
                                <option value="ingredient">Ingredient</option>
                                <option value="recipe">Recipe</option>
                            </select>
                        </label>
                        <label className="field">
                            <span>{"Ingredient" if kind == "ingredient" else "Recipe"}</span>
                            <select
                                name="use-target"
                                value={target}
                                onChange={lambda (e: any) { target = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                {[
                                    <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                    for i in choices_ing
                                ]
                                    if kind == "ingredient"
                                    else [
                                        <option key={x.id} value={x.id}>{x.name}</option>
                                        for x in choices_rec
                                    ]}
                            </select>
                        </label>
                        <label className="field narrow">
                            <span>Quantity ({unit_label})</span>
                            <input
                                name="use-quantity"
                                inputMode="decimal"
                                value={quantity}
                                onInput={lambda (e: any) { quantity = e.target.value; }}
                            />
                        </label>
                        <button type="submit" className="primary" disabled={adding}>
                            {"Saving…" if adding else "Save"}
                        </button>
                    </div>
                    {<p className="error" role="alert">{use_error}</p> if use_error != "" else None}
                    {<p className="muted small">Your larder is empty: <Link
                            to="/larder"
                        >add ingredients</Link> first.</p>
                        if kind == "ingredient" and len(ingredients) == 0
                        else None}
                </form>
            </div>
            <div className="stack">
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">No allergens, at any depth.</p>
                        if len(r.allergens) == 0
                        else None}
                    <ul className="allergens">
                        {[
                            <li key={a.allergen}>
                                <span className={"chip " + a.allergen}>{a.allergen}</span>
                                <ul className="sources">
                                    {[
                                        <Source key={str(n)} s={s} />
                                        for (n, s) in enumerate(a.sources)
                                    ]}
                                </ul>
                            </li>
                            for a in r.allergens
                        ]}
                    </ul>
                </div>
                <Substitutes recipe_id={id} allergens={[a.allergen for a in r.allergens]} />
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={l.id} className="list-row">
                                <Link to={"/recipe/" + l.id} className="grow">{l.name}</Link>
                                <span className="muted small">
                                    {"directly" if l.depth == 1 else "through " + l.via}
                                </span>
                            </li>
                            for l in r.used_in
                        ]}
                    </ul>
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps written yet.</p> if len(r.steps) == 0 else None}
                    <ol className="steps">
                        {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(r.steps)]}
                    </ol>
                </div>
            </div>
        </div>
    </section>;
}
