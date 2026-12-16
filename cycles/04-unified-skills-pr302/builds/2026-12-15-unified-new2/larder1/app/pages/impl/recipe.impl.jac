impl page(id: str) -> JsxPage {
    has r: RecipeDetail | None = None;
    has loading: bool = True;
    has problem: str = "";
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has pick: str = "";
    has amount: str = "";
    has use_problem: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has edit_problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            r = await recipe_detail(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        pick = "";
        amount = "";
        use_problem = "";
        await load();
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_problem = "";
        if pick == "" {
            use_problem = "Choose an ingredient or a recipe.";
            return;
        }
        q = parseFloat(amount);
        if isNaN(q) {
            use_problem = "Give a quantity, such as 250.";
            return;
        }
        parts = pick.split(":");
        adding = True;
        try {
            r = await set_use(id, parts[0], parts[1], q);
            pick = "";
            amount = "";
            recipes = await list_recipes();
        } except RemoteError as err {
            use_problem = err.detail;
        }
        adding = False;
    }

    async def drop_use(u: UseView) {
        use_problem = "";
        try {
            r = await remove_use(id, u.kind, u.id);
        } except RemoteError as err {
            use_problem = err.detail;
        }
    }

    async def change_qty(u: UseView, text: str) {
        q = parseFloat(text);
        if isNaN(q) or q == u.qty {
            return;
        }
        use_problem = "";
        try {
            r = await set_use(id, u.kind, u.id, q);
        } except RemoteError as err {
            use_problem = err.detail;
        }
    }

    def start_edit {
        if r is not None {
            name = r.name;
            servings = str(r.servings);
            steps = "\n".join(r.steps);
            edit_problem = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parseInt(servings);
        if isNaN(count) {
            edit_problem = "Servings is a whole number, such as 4.";
            return;
        }
        try {
            r = await update_recipe(id, name, count, steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_problem = err.detail;
        }
    }

    async def remove_recipe {
        if r is None or not window.confirm(f"Delete {r.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    unit_of = {("ingredient:" + i.id): i.unit for i in ingredients};
    chosen_unit = unit_of.get(pick, "servings" if pick.startswith("recipe:") else "");

    if r is None {
        return <section>
            <p><Link to="/recipes">← Recipes</Link></p>
            <ErrorBox message={problem} onRetry={load} />
            {<Spinner /> if loading else None}
        </section>;
    }
    return <section>
        <p><Link to="/recipes">← Recipes</Link></p>
        {<form className="card stack" onSubmit={save_edit}>
            <div className="row wrap">
                <label className="grow">Name
                        <input
                        name="name"
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Servings
                        <input
                        name="servings"
                        className="num"
                        type="number"
                        min="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label>Steps, one per line
                    <textarea
                    name="steps"
                    rows={6}
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            <ErrorBox message={edit_problem} />
            <div className="row">
                <button type="submit" className="primary">Save</button>
                <button
                    type="button"
                    className="ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="row between">
                <h1>{r.name}</h1>
                <div className="row">
                    <button className="ghost" onClick={start_edit}>Edit</button>
                    <button className="ghost danger" onClick={remove_recipe}>Delete</button>
                </div>
            </div>}
        <ErrorBox message={problem} onRetry={load} />
        <div className="kv">
            <div>
                <span className="muted small">Cost per serving</span>
                <strong>{money(r.per_serving)}</strong>
            </div>
            <div>
                <span className="muted small">Whole recipe</span>
                <strong>{money(r.total)}</strong>
            </div>
            <div>
                <span className="muted small">Makes</span>
                <strong>{plural(r.servings, "serving")}</strong>
            </div>
        </div>
        <div className="cols">
            <div>
                <div className="card">
                    <h2>What it uses</h2>
                    {<p className="muted">Nothing yet. Add ingredients or other recipes below.</p>
                        if len(r.uses) == 0
                        else None}
                    {<table>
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
                                <tr key={u.kind + u.id}>
                                    <td>
                                        {<Link to={"/recipe/" + u.id}>{u.name}</Link>
                                            if u.kind == "recipe"
                                            else u.name}
                                        {<span className="muted small"> (recipe)</span>
                                            if u.kind == "recipe"
                                            else None}
                                        <div><AllergenTags items={u.allergens} /></div>
                                    </td>
                                    <td className="num">
                                        <input
                                            className="num"
                                            aria-label={"Quantity of " + u.name}
                                            defaultValue={qty_text(u.qty)}
                                            onBlur={lambda (e: any) { change_qty(u, e.target.value) }}
                                        />
                                        <span className="muted small">{" " + u.unit}</span>
                                    </td>
                                    <td className="num">{money(u.cost)}</td>
                                    <td>
                                        <button
                                            className="ghost small danger"
                                            aria-label={"Remove " + u.name}
                                            onClick={lambda { drop_use(u) }}
                                        >✕</button>
                                    </td>
                                </tr>
                                for u in r.uses
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td>Total</td>
                                <td />
                                <td className="num">{money(r.total)}</td>
                                <td />
                            </tr>
                        </tfoot>
                    </table>
                        if len(r.uses) > 0
                        else None}
                    <form className="row wrap add-use" onSubmit={add_use}>
                        <label className="grow">Add
                            <select
                                name="pick"
                                value={pick}
                                onChange={lambda (e: any) { pick = e.target.value; }}
                            >
                                <option value="">Choose…</option>
                                <optgroup label="Ingredients">
                                    {[
                                        <option key={i.id} value={"ingredient:" + i.id}>
                                            {i.name + " (" + i.unit + ")"}
                                        </option>
                                        for i in ingredients
                                    ]}
                                </optgroup>
                                <optgroup label="Recipes">
                                    {[
                                        <option key={o.id} value={"recipe:" + o.id}>
                                            {o.name}
                                        </option>
                                        for o in recipes
                                        if o.id != id
                                    ]}
                                </optgroup>
                            </select></label>
                        <label>
                            {"Quantity" + (" (" + chosen_unit + ")" if chosen_unit != "" else "")}
                            <input
                                name="amount"
                                className="num"
                                inputMode="decimal"
                                value={amount}
                                onInput={lambda (e: any) { amount = e.target.value; }}
                            />
                        </label>
                        <button type="submit" className="primary" disabled={adding}>
                            {"Adding…" if adding else "Add"}
                        </button>
                    </form>
                    <ErrorBox message={use_problem} />
                    {<p className="hint">Your larder is empty: <Link
                            to="/larder"
                        >add ingredients</Link> first.</p>
                        if len(ingredients) == 0
                        else None}
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps written.</p>
                        if len(r.steps) == 0
                        else <ol className="steps">
                            {[<li key={n}>{s}</li> for (n, s) in enumerate(r.steps)]}
                        </ol>}
                </div>
            </div>
            <div>
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">None of the six allergens, however deep.</p>
                        if len(r.allergens) == 0
                        else None}
                    {[
                        <div key={a.allergen} className="allergen">
                            <AllergenTags items={[a.allergen]} />
                            {<div className="small">{"From " + ", ".join(a.direct)}</div>
                                if len(a.direct) > 0
                                else None}
                            {<div className="small">{"Brought in by " + ", ".join(a.via)}</div>
                                if len(a.via) > 0
                                else None}
                            {[<div key={p} className="path">{p}</div> for p in a.paths]}
                        </div>
                        for a in r.allergens
                    ]}
                </div>
                <Substitutes recipe_id={id} allergens={[a.allergen for a in r.allergens]} />
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No recipe uses this one.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="plain">
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                <span className="muted small">
                                    {" directly"
                                        if u.depth == 1
                                        else " through " + plural(u.depth - 1, "other recipe")}
                                </span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                </div>
            </div>
        </div>
    </section>;
}
