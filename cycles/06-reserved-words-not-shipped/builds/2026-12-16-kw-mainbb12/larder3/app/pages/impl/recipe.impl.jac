impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has choices: list[Choice] = [];
    has pick: str = "";
    has qty: str = "";
    has use_error: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has e_name: str = "";
    has e_serves: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has saving: bool = False;
    has page_error: str = "";
    has qty_edit: str = "";
    has qty_value: str = "";

    async def load_choices {
        try {
            choices = await recipe_choices(id);
        } except RemoteError as e {
            use_error = "Couldn't load what you can add: " + e.detail;
        }
    }

    async def load {
        loading = True;
        load_error = "";
        try {
            recipe = await get_recipe(id);
            await load_choices();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        use_error = "";
        page_error = "";
        pick = "";
        qty = "";
        qty_edit = "";
        await load();
    }

    picked = [c for c in choices if c.id == pick];
    pick_unit = picked[0].unit if len(picked) > 0 else "";
    ingredients = [c for c in choices if c.kind == "ingredient"];
    others = [c for c in choices if c.kind == "recipe"];

    async def add_use(e: any) {
        e.preventDefault();
        use_error = "";
        amount = float(qty) if qty.strip() != "" else 0.0;
        if pick == "" {
            use_error = "Pick an ingredient or a recipe to add.";
            return;
        }
        if amount != amount or amount <= 0 {
            use_error = "Enter a quantity of more than 0.";
            return;
        }
        adding = True;
        try {
            recipe = await set_use(id, pick, amount);
            pick = "";
            qty = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
        adding = False;
    }

    async def save_qty(u: UseView) {
        use_error = "";
        amount = float(qty_value) if qty_value.strip() != "" else 0.0;
        if amount != amount or amount <= 0 {
            use_error = "Enter a quantity of more than 0.";
            return;
        }
        try {
            recipe = await set_use(id, u.id, amount);
            qty_edit = "";
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    async def drop_use(u: UseView) {
        use_error = "";
        try {
            recipe = await remove_use(id, u.id);
        } except RemoteError as err {
            use_error = err.detail;
        }
    }

    def start_edit {
        if recipe is not None {
            e_name = recipe.name;
            e_serves = str(recipe.servings);
            e_steps = "\n".join(recipe.steps);
            edit_error = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_error = "";
        count = int(e_serves) if e_serves.strip().isdigit() else 0;
        if count < 1 {
            edit_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        saving = True;
        try {
            recipe = await update_recipe(id, e_name, count, e_steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_error = err.detail;
        }
        saving = False;
    }

    async def remove_recipe {
        page_error = "";
        if recipe is None or not window.confirm(f"Delete {recipe.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            page_error = err.detail;
        }
    }

    if loading and recipe is None {
        return <Loading text="Loading the recipe…" />;
    }
    if recipe is None {
        return <section className="card">
            <h1>Recipe not found</h1>
            <ErrorBox message={load_error} onRetry={load} />
            <Link to="/recipes">Back to your recipes</Link>
        </section>;
    }
    r: RecipeDetail = recipe;
    return <>
        <div className="page-head">
            <div>
                <p className="small"><Link to="/recipes">← Recipes</Link></p>
                <h1>{r.name}</h1>
                <p>Makes {r.servings} serving{"" if r.servings == 1 else "s"}</p>
            </div>
            <div className="actions">
                <button className="btn" onClick={start_edit}>Edit details</button>
                <button className="btn danger" onClick={remove_recipe}>Delete</button>
            </div>
        </div>
        <ErrorBox message={page_error} />
        <div className="grid-2">
            <div>
                {<section className="card" aria-labelledby="edit-head">
                    <h2 id="edit-head">Edit details</h2>
                    <form onSubmit={save_edit}>
                        <div className="row">
                            <div className="field" style={{"flex": "3"}}>
                                <label htmlFor="ed-name">Name</label>
                                <input
                                    id="ed-name"
                                    value={e_name}
                                    onInput={lambda (e: any) { e_name = e.target.value; }}
                                />
                            </div>
                            <div className="field">
                                <label htmlFor="ed-serves">Servings</label>
                                <input
                                    id="ed-serves"
                                    type="number"
                                    min="1"
                                    step="1"
                                    value={e_serves}
                                    onInput={lambda (e: any) { e_serves = e.target.value; }}
                                />
                            </div>
                        </div>
                        <div className="field">
                            <label htmlFor="ed-steps">Steps, one per line</label>
                            <textarea
                                id="ed-steps"
                                rows={8}
                                value={e_steps}
                                onInput={lambda (e: any) { e_steps = e.target.value; }}
                            ></textarea>
                        </div>
                        <ErrorBox message={edit_error} />
                        <div className="row">
                            <button className="btn primary" type="submit" disabled={saving}>
                                {"Saving…" if saving else "Save"}
                            </button>
                            <button
                                className="btn"
                                type="button"
                                onClick={lambda { editing = False; }}
                            >Cancel</button>
                        </div>
                    </form>
                </section>
                    if editing
                    else None}
                <section className="card" aria-labelledby="uses-head">
                    <h2 id="uses-head">Uses</h2>
                    {<p className="empty">Nothing yet. Add ingredients or other recipes below.</p>
                        if len(r.uses) == 0
                        else None}
                    {<div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>What</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th><span className="sr-only">Actions</span></th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={u.id}>
                                        <td>
                                            {<Link to={"/recipe/" + u.id}><b>{u.name}</b></Link>
                                                if u.kind == "recipe"
                                                else <b>{u.name}</b>}
                                            {" "}
                                            {<span className="tag plain">recipe</span>
                                                if u.kind == "recipe"
                                                else None}
                                            {<div className="chips" style={{"marginTop": "0.2rem"}}>
                                                {[
                                                    <span key={a} className="tag">{a}</span>
                                                    for a in u.allergens
                                                ]}
                                            </div>
                                                if len(u.allergens) > 0
                                                else None}
                                        </td>
                                        <td className="num">
                                            {<span
                                                className="row"
                                                style={{"justifyContent": "flex-end", "flexWrap": "nowrap"}}
                                            >
                                                <input
                                                    aria-label={"Quantity of " + u.name}
                                                    type="number"
                                                    min="0"
                                                    step="any"
                                                    value={qty_value}
                                                    style={{"width": "90px"}}
                                                    onInput={lambda (e: any) { qty_value = e.target.value; }}
                                                />
                                                <button
                                                    className="btn small primary"
                                                    onClick={lambda { save_qty(u) }}
                                                >Save</button>
                                            </span>
                                                if qty_edit == u.id
                                                else <span>{amount(u.quantity, u.unit)}</span>}
                                        </td>
                                        <td className="num">{money(u.cost)}</td>
                                        <td>
                                            <div className="actions">
                                                {<button
                                                    className="btn small"
                                                    onClick={lambda {
                                                        qty_edit = u.id;
                                                        qty_value = str(u.quantity);
                                                    }}
                                                >Change</button>
                                                    if qty_edit != u.id
                                                    else <button
                                                        className="btn small"
                                                        onClick={lambda { qty_edit = ""; }}
                                                    >Cancel</button>}
                                                <button
                                                    className="btn small danger"
                                                    aria-label={"Remove " + u.name}
                                                    onClick={lambda { drop_use(u) }}
                                                >Remove</button>
                                            </div>
                                        </td>
                                    </tr>
                                    for u in r.uses
                                ]}
                            </tbody>
                        </table>
                    </div>
                        if len(r.uses) > 0
                        else None}
                    <form onSubmit={add_use} style={{"marginTop": "1rem"}}>
                        <div className="row">
                            <div className="field" style={{"flex": "3", "minWidth": "180px"}}>
                                <label htmlFor="use-pick">Add an ingredient or recipe</label>
                                <select
                                    id="use-pick"
                                    value={pick}
                                    onChange={lambda (e: any) { pick = e.target.value; }}
                                >
                                    <option value="">Choose…</option>
                                    {<optgroup label="Ingredients">
                                        {[
                                            <option
                                                key={c.id}
                                                value={c.id}
                                            >{c.name} ({c.unit})</option>
                                            for c in ingredients
                                        ]}
                                    </optgroup>
                                        if len(ingredients) > 0
                                        else None}
                                    {<optgroup label="Recipes">
                                        {[
                                            <option key={c.id} value={c.id}>{c.name}</option>
                                            for c in others
                                        ]}
                                    </optgroup>
                                        if len(others) > 0
                                        else None}
                                </select>
                            </div>
                            <div className="field">
                                <label htmlFor="use-qty">Quantity{" (" + pick_unit + ")"
                                        if pick_unit != ""
                                        else ""}</label>
                                <input
                                    id="use-qty"
                                    type="number"
                                    min="0"
                                    step="any"
                                    value={qty}
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                />
                            </div>
                            <div className="field" style={{"flex": "0 0 auto", "minWidth": "0"}}>
                                <button className="btn primary" type="submit" disabled={adding}>
                                    {"Adding…" if adding else "Add"}
                                </button>
                            </div>
                        </div>
                        {<p className="muted small">Your larder is empty. <Link
                                to="/larder"
                            >Add ingredients</Link> first.</p>
                            if len(ingredients) == 0
                            else None}
                        <ErrorBox message={use_error} />
                    </form>
                </section>
                <section className="card" aria-labelledby="steps-head">
                    <h2 id="steps-head">Steps</h2>
                    {<ol className="steps">
                        {[<li key={str(n) + s}>{s}</li> for (n, s) in enumerate(r.steps)]}
                    </ol>
                        if len(r.steps) > 0
                        else <p
                            className="muted"
                        >No steps yet. Use “Edit details” to write them.</p>}
                </section>
            </div>
            <div>
                <section className="card" aria-labelledby="cost-head">
                    <h2 id="cost-head">Cost</h2>
                    <div className="stats">
                        <div className="stat">
                            <span className="muted small">Per serving</span>
                            <b>{money(r.cost_per_serving)}</b>
                        </div>
                        <div className="stat">
                            <span className="muted small">Whole recipe</span>
                            <b>{money(r.total_cost)}</b>
                        </div>
                    </div>
                </section>
                <section className="card" aria-labelledby="allergen-head">
                    <h2 id="allergen-head">Allergens</h2>
                    {<p className="muted">None of the six allergens, at any depth.</p>
                        if len(r.allergens) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={a.allergen} style={{"display": "block"}}>
                                <span className="tag">{a.allergen}</span>
                                <ul className="sources small">
                                    {[
                                        <li key={a.allergen + p.ingredient + " ".join(p.via)}>
                                            <b>{p.ingredient}</b>
                                            {<span
                                                className="muted"
                                            > — directly in this recipe</span>
                                                if len(p.via) == 0
                                                else <span className="muted"> — brought in by <b>
                                                        {p.via[0]}
                                                    </b>{" (via " + " › ".join(p.via[1:]) + ")"
                                                        if len(p.via) > 1
                                                        else ""}</span>}
                                        </li>
                                        for p in a.sources
                                    ]}
                                </ul>
                            </li>
                            for a in r.allergens
                        ]}
                    </ul>
                </section>
                <section className="card" aria-labelledby="subs-head">
                    <h2 id="subs-head">Substitutes</h2>
                    <Substitutes recipe_id={r.id} allergens={[a.allergen for a in r.allergens]} />
                </section>
                <section className="card" aria-labelledby="usedin-head">
                    <h2 id="usedin-head">Used in</h2>
                    {<p className="muted">No other recipe uses this one.</p>
                        if len(r.used_in) == 0
                        else None}
                    <ul className="list">
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                <span className="muted small">
                                    {"directly" if u.depth == 1 else f"{u.depth} levels up"}
                                </span>
                            </li>
                            for u in r.used_in
                        ]}
                    </ul>
                </section>
            </div>
        </div>
    </>;
}
