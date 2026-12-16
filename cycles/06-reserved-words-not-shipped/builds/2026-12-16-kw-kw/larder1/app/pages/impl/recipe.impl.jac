impl page(id: str) -> JsxPage {
    has detail: RecipeDetail = RecipeDetail(id="", name="", servings=1);
    has options: UseOptions = UseOptions();
    has loading: bool = True;
    has load_error: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has saving: bool = False;
    has add_kind: str = "ingredient";
    has add_target: str = "";
    has add_qty: str = "";
    has add_error: str = "";
    has adding: bool = False;
    has use_error: str = "";
    has delete_error: str = "";
    has sub_allergen: str = "";
    has sub_loading: bool = False;
    has sub_result: SubstituteResult = SubstituteResult(allergen="");

    ready = detail.id == id;
    picked_ing = [i for i in options.ingredients if i.id == add_target];
    add_unit = (picked_ing[0].unit if len(picked_ing) > 0 else "")
        if add_kind == "ingredient"
        else "servings";
    choices = [RecipeRef(id=i.id, name=i.name) for i in options.ingredients]
        if add_kind == "ingredient"
        else options.recipes;
    ing_uses = [u for u in detail.uses if u.kind == "ingredient"];
    sub_uses = [u for u in detail.uses if u.kind == "recipe"];

    async def load {
        loading = True;
        load_error = "";
        try {
            got = await recipe_detail(id);
            opts = await use_options(id);
            detail = got;
            options = opts;
        } except RemoteError as err {
            load_error = err.detail or "Couldn't load this recipe.";
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        add_error = "";
        use_error = "";
        delete_error = "";
        add_target = "";
        add_qty = "";
        sub_allergen = "";
        sub_result = SubstituteResult(allergen="");
        await load();
    }

    async def ask_ai {
        picked_allergen = sub_allergen
            if sub_allergen != ""
            else (detail.allergens[0].allergen if len(detail.allergens) > 0 else "");
        if picked_allergen == "" {
            return;
        }
        sub_allergen = picked_allergen;
        sub_loading = True;
        sub_result = SubstituteResult(allergen=picked_allergen);
        try {
            sub_result = await suggest_substitutes(id, picked_allergen);
        } except RemoteError as err {
            sub_result = SubstituteResult(
                allergen=picked_allergen,
                error=err.detail or "Couldn't reach Larder. Check your connection and try again.",
            );
        }
        sub_loading = False;
    }

    def start_edit {
        e_name = detail.name;
        e_servings = str(detail.servings);
        e_steps = "\n".join(detail.steps);
        edit_error = "";
        editing = True;
    }

    async def save(e: any) {
        e.preventDefault();
        edit_error = "";
        count = parseInt(e_servings);
        if e_name.strip() == "" {
            edit_error = "Give the recipe a name.";
            return;
        }
        if isNaN(count) or count < 1 {
            edit_error = "Servings must be 1 or more.";
            return;
        }
        saving = True;
        try {
            detail = await update_recipe(
                RecipeForm(id=id, name=e_name, servings=count, steps=e_steps.split("\n"))
            );
            editing = False;
        } except RemoteError as err {
            edit_error = err.detail or "Couldn't save the recipe.";
        }
        saving = False;
    }

    def pick_kind(kind: str) {
        add_kind = kind;
        add_target = "";
        add_error = "";
    }

    async def add(e: any) {
        e.preventDefault();
        add_error = "";
        qty = parseFloat(add_qty);
        if add_target == "" {
            add_error = "Pick an ingredient." if add_kind == "ingredient" else "Pick a recipe.";
            return;
        }
        if isNaN(qty) or qty <= 0 {
            add_error = "Enter a quantity above zero.";
            return;
        }
        adding = True;
        try {
            detail = await set_use(id, add_kind, add_target, qty);
            add_target = "";
            add_qty = "";
        } except RemoteError as err {
            add_error = err.detail or "Couldn't add that.";
        }
        adding = False;
    }

    async def drop_use(u: UseView) {
        use_error = "";
        try {
            detail = await remove_use(id, u.kind, u.id);
        } except RemoteError as err {
            use_error = err.detail or "Couldn't remove that.";
        }
    }

    async def drop_recipe {
        delete_error = "";
        if not window.confirm(f"Delete the recipe {detail.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/");
        } except RemoteError as err {
            delete_error = err.detail or "Couldn't delete the recipe.";
        }
    }

    def use_row(u: UseView) -> JsxElement {
        return <li key={u.kind + u.id} className="list-row">
            <div className="grow">
                <div className="row-title">
                    {<Link to={"/recipe/" + u.id}>{u.name}</Link> if u.kind == "recipe" else u.name}
                </div>
                <div className="muted small">{amount(u.qty)} {u.unit}</div>
                {<div className="chips">
                    {[<span key={a} className="chip allergen">{a}</span> for a in u.allergens]}
                </div>
                    if len(u.allergens) > 0
                    else None}
            </div>
            <span className="row-num">{money(u.cost)}</span>
            <div className="row-actions">
                <button
                    type="button"
                    className="btn small"
                    onClick={lambda {
                        add_kind = u.kind;
                        add_target = u.id;
                        add_qty = str(u.qty);
                        add_error = "";
                    }}
                    aria-label={"Change the quantity of " + u.name}
                >Change</button>
                <button
                    type="button"
                    className="btn small danger"
                    onClick={lambda { drop_use(u) }}
                    aria-label={"Remove " + u.name}
                >Remove</button>
            </div>
        </li>;
    }

    def source_line(s: AllergenSource) -> JsxElement {
        return <li key={s.ingredient + "|" + "|".join(s.path)}>
            <strong>{s.ingredient}</strong>
            {(<span> — directly in this recipe</span>)
                if len(s.path) == 0
                else (<span> — via <strong>{s.path[0]}</strong>{(" › " + " › ".join(s.path[1:]))
                        if len(s.path) > 1
                        else ""}</span>)}
        </li>;
    }

    return <section className="page">
        <Link to="/" className="back">← All recipes</Link>
        {<Loading label="Loading the recipe…" /> if loading and not ready else None}
        {<Problem message={load_error} retry={load} /> if load_error != "" else None}
        {<>
            {<div className="page-head">
                <div>
                    <h1>{detail.name}</h1>
                    <p className="muted">Makes {detail.servings} {"serving"
                            if detail.servings == 1
                            else "servings"}</p>
                </div>
                <div className="actions">
                    <button type="button" className="btn" onClick={start_edit}>Edit</button>
                    <button
                        type="button"
                        className="btn danger"
                        onClick={drop_recipe}
                    >Delete</button>
                </div>
            </div>
                if not editing
                else <form className="card stack" onSubmit={save} aria-label="Edit recipe">
                    <h2>Edit recipe</h2>
                    <div className="row2">
                        <label className="field">
                            <span>Name</span>
                            <input
                                value={e_name}
                                onChange={lambda (e: any) { e_name = e.target.value; }}
                            />
                        </label>
                        <label className="field">
                            <span>Servings</span>
                            <input
                                type="number"
                                min="1"
                                step="1"
                                value={e_servings}
                                onChange={lambda (e: any) { e_servings = e.target.value; }}
                            />
                        </label>
                    </div>
                    <label className="field">
                        <span>Steps, one per line</span>
                        <textarea
                            rows={8}
                            value={e_steps}
                            onChange={lambda (e: any) { e_steps = e.target.value; }}
                            placeholder="Preheat the oven to 200°C.\nMix the flour and water."
                        ></textarea>
                    </label>
                    {<div className="state problem" role="alert">
                        <span className="problem-text">{edit_error}</span>
                    </div>
                        if edit_error != ""
                        else None}
                    <div className="actions">
                        <button type="submit" className="btn primary" disabled={saving}>
                            {"Saving…" if saving else "Save"}
                        </button>
                        <button
                            type="button"
                            className="btn ghost"
                            onClick={lambda { editing = False; }}
                        >Cancel</button>
                    </div>
                </form>}
            {<div className="state problem" role="alert">
                <span className="problem-text">{delete_error}</span>
            </div>
                if delete_error != ""
                else None}
            <div className="card stat-row">
                <div className="stat">
                    <span className="stat-label">Cost per serving</span>
                    <span className="stat-value">{money(detail.cost_per_serving)}</span>
                </div>
                <div className="stat">
                    <span className="stat-label">Whole batch</span>
                    <span className="stat-value">{money(detail.batch_cost)}</span>
                </div>
                <div className="stat">
                    <span className="stat-label">Allergens</span>
                    <span className="stat-value">{len(detail.allergens)}</span>
                </div>
                {<p className="muted small grow">Not priced yet, so counted as free: {", ".join(
                        detail.unpriced
                    )}.</p>
                    if len(detail.unpriced) > 0
                    else None}
            </div>
            <div className="cols">
                <div className="stack">
                    <div className="card stack">
                        <h2>What it uses</h2>
                        {<Empty>
                            <p
                            >Nothing yet. Add ingredients from your larder, or other recipes such as a sauce or a dough.</p>
                        </Empty>
                            if len(detail.uses) == 0
                            else None}
                        {<div className="stack">
                            <h3 className="muted small">Ingredients</h3>
                            <ul className="list">{[use_row(u) for u in ing_uses]}</ul>
                        </div>
                            if len(ing_uses) > 0
                            else None}
                        {<div className="stack">
                            <h3 className="muted small">Recipes</h3>
                            <ul className="list">{[use_row(u) for u in sub_uses]}</ul>
                        </div>
                            if len(sub_uses) > 0
                            else None}
                        {<div className="state problem" role="alert">
                            <span className="problem-text">{use_error}</span>
                        </div>
                            if use_error != ""
                            else None}
                        <form className="stack" onSubmit={add} aria-label="Add to the recipe">
                            <div className="segmented" role="tablist">
                                <button
                                    type="button"
                                    role="tab"
                                    aria-selected={add_kind == "ingredient"}
                                    className={"seg active" if add_kind == "ingredient" else "seg"}
                                    onClick={lambda { pick_kind("ingredient"); }}
                                >Ingredient</button>
                                <button
                                    type="button"
                                    role="tab"
                                    aria-selected={add_kind == "recipe"}
                                    className={"seg active" if add_kind == "recipe" else "seg"}
                                    onClick={lambda { pick_kind("recipe"); }}
                                >Another recipe</button>
                            </div>
                            <div className="row3">
                                <label className="field">
                                    <span>
                                        {"Ingredient" if add_kind == "ingredient" else "Recipe"}
                                    </span>
                                    <select
                                        value={add_target}
                                        onChange={lambda (e: any) { add_target = e.target.value; }}
                                    >
                                        <option value="">Choose…</option>
                                        {[
                                            <option key={c.id} value={c.id}>{c.name}</option>
                                            for c in choices
                                        ]}
                                    </select>
                                </label>
                                <label className="field">
                                    <span>
                                        {"Quantity"
                                            if add_unit == ""
                                            else "Quantity (" + add_unit + ")"}
                                    </span>
                                    <input
                                        type="number"
                                        min="0"
                                        step="any"
                                        inputMode="decimal"
                                        value={add_qty}
                                        onChange={lambda (e: any) { add_qty = e.target.value; }}
                                    />
                                </label>
                                <button type="submit" className="btn primary" disabled={adding}>
                                    {"Adding…" if adding else "Add"}
                                </button>
                            </div>
                            {<p className="muted small">Your larder is empty. <Link
                                    to="/larder"
                                >Add ingredients</Link> first.</p>
                                if add_kind == "ingredient" and len(options.ingredients) == 0
                                else None}
                            {<p className="muted small">You have no other recipes yet.</p>
                                if add_kind == "recipe" and len(options.recipes) == 0
                                else None}
                            {<div className="state problem" role="alert">
                                <span className="problem-text">{add_error}</span>
                            </div>
                                if add_error != ""
                                else None}
                        </form>
                    </div>
                    <div className="card stack">
                        <h2>Steps</h2>
                        {<ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(detail.steps)]}
                        </ol>
                            if len(detail.steps) > 0
                            else <p className="muted">No steps yet. Use Edit to write them.</p>}
                    </div>
                </div>
                <div className="stack">
                    <div className="card stack">
                        <h2>Allergens</h2>
                        {<p className="muted">None of the fixed allergens, at any depth.</p>
                            if len(detail.allergens) == 0
                            else None}
                        {<div>
                            {[
                                <div key={a.allergen} className="allergen-block">
                                    <span className="chip allergen">{a.allergen}</span>
                                    <ul className="source-list">
                                        {[source_line(s) for s in a.sources]}
                                    </ul>
                                </div>
                                for a in detail.allergens
                            ]}
                        </div>
                            if len(detail.allergens) > 0
                            else None}
                    </div>
                    <div className="card stack" aria-label="Substitutes">
                        <h2>Substitutes <span className="ai-badge">AI</span></h2>
                        {<p
                            className="muted"
                        >Nothing here carries an allergen, so there's nothing to swap.</p>
                            if len(detail.allergens) == 0
                            else None}
                        {<div className="stack">
                            <p
                                className="muted small"
                            >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
                            <div className="row3">
                                <label className="field">
                                    <span>Allergen to avoid</span>
                                    <select
                                        value={sub_allergen if sub_allergen != "" else detail.allergens[0].allergen}
                                        disabled={sub_loading}
                                        onChange={lambda (e: any) {
                                            sub_allergen = e.target.value;
                                            sub_result = SubstituteResult(allergen="");
                                        }}
                                    >
                                        {[
                                            <option key={a.allergen} value={a.allergen}>
                                                {a.allergen}
                                            </option>
                                            for a in detail.allergens
                                        ]}
                                    </select>
                                </label>
                                <span></span>
                                <button
                                    type="button"
                                    className="btn primary"
                                    onClick={ask_ai}
                                    disabled={sub_loading}
                                >{"Asking…" if sub_loading else "Suggest substitutes"}</button>
                            </div>
                            {<Loading label="AI is thinking of substitutes…" />
                                if sub_loading
                                else None}
                            {<Problem message={sub_result.error} retry={ask_ai} />
                                if sub_result.error != "" and not sub_loading
                                else None}
                            {<div>
                                <p
                                    className="muted small"
                                >{sub_result.allergen.capitalize()} comes from {", ".join(
                                        sub_result.brought_by
                                    )}.</p>
                                {[
                                    <div key={str(n)} className="suggestion">
                                        <div className="swap">
                                            {x.ingredient}
                                            <span className="arrow">→</span>
                                            {x.substitute}
                                        </div>
                                        <p className="muted small">{x.reason}</p>
                                    </div>
                                    for (n, x) in enumerate(sub_result.suggestions)
                                ]}
                            </div>
                                if len(sub_result.suggestions) > 0 and not sub_loading
                                else None}
                        </div>
                            if len(detail.allergens) > 0
                            else None}
                    </div>
                    <div className="card stack">
                        <h2>Used in</h2>
                        {<p className="muted">No recipe uses {detail.name} yet.</p>
                            if len(detail.used_in) == 0
                            else None}
                        {<ul className="list">
                            {[
                                <li key={r.id} className="list-row">
                                    <div className="grow row-title">
                                        <Link to={"/recipe/" + r.id}>{r.name}</Link>
                                    </div>
                                    <span className="chip kind">
                                        {"directly" if r.direct else "through another recipe"}
                                    </span>
                                </li>
                                for r in detail.used_in
                            ]}
                        </ul>
                            if len(detail.used_in) > 0
                            else None}
                    </div>
                </div>
            </div>
        </>
            if ready
            else None}
    </section>;
}
