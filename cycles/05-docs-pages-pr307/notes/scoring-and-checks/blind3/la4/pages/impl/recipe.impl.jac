impl UseRow(u: UseView, onQty: any, onRemove: any) -> JsxElement {
    has draft: str = amount(u.qty);
    has busy: bool = False;

    async def save {
        value = float(draft.strip() or "nan");
        if not (value > 0) or value == u.qty {
            draft = amount(u.qty);
            return;
        }
        busy = True;
        await onQty(u.id, value);
        busy = False;
    }

    async def keys(e: any) {
        if e.key == "Enter" {
            e.preventDefault();
            await save();
        }
    }

    return <li className="use-row">
        <div className="use-name">
            {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                if u.kind == "recipe"
                else <span>{u.name}</span>}
            <span className="use-kind">{"recipe" if u.kind == "recipe" else "ingredient"}</span>
        </div>
        <div className="use-qty">
            <input
                aria-label={"Quantity of " + u.name}
                inputMode="decimal"
                value={draft}
                disabled={busy}
                onInput={lambda (e: any) { draft = e.target.value; }}
                onBlur={save}
                onKeyDown={keys}
            />
            <span className="muted">{u.unit}</span>
        </div>
        <span className="use-cost">{money(u.cost)}</span>
        <span className="chips use-allergens">
            {[<span key={a} className="chip">{a}</span> for a in u.allergens]}
        </span>
        <button
            type="button"
            className="btn btn-danger-ghost btn-small"
            aria-label={"Remove " + u.name}
            onClick={lambda { onRemove(u.id, u.name) }}
        >Remove</button>
    </li>;
}

impl AllergenList(items: list[AllergenView]) -> JsxElement {
    if len(items) == 0 {
        return <p className="ok-note"><span
                className="chip chip-ok"
            >none</span> Nothing in this recipe carries any of the six allergens.</p>;
    }
    return <ul className="allergens">
        {[
            <li key={a.allergen} className="allergen-row">
                <span className="chip">{a.allergen}</span>
                <ul className="paths">
                    {[
                        <li key={str(i)}>
                            {<span>{p.ingredient} <span
                                    className="muted"
                                >used directly</span></span>
                                if p.via == ""
                                else <span>
                                    <span className="muted">via </span>
                                    <Link to={"/recipe/" + p.via_id}>{p.via}</Link>
                                    {<span className="muted"> → {" → ".join(p.chain[1:])}</span>
                                        if len(p.chain) > 1
                                        else None}
                                    <span className="muted"> · </span>
                                    {p.ingredient}
                                </span>}
                        </li>
                        for (i, p) in enumerate(a.paths)
                    ]}
                </ul>
            </li>
            for a in items
        ]}
    </ul>;
}

impl page(id: str) -> JsxPage {
    has recipe: RecipeDetail | None = None;
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has loading: bool = True;
    has problem: str = "";
    has useProblem: str = "";
    has picked: str = "";
    has qty: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has editName: str = "";
    has editServings: str = "";
    has editSteps: str = "";
    has editProblem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            recipe = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        editing = False;
        useProblem = "";
        await load();
    }

    async def add(e: any) {
        e.preventDefault();
        value = float(qty.strip() or "nan");
        if picked == "" {
            useProblem = "Pick an ingredient or a recipe to add.";
            return;
        }
        if not (value > 0) {
            useProblem = "Enter a quantity greater than 0.";
            return;
        }
        adding = True;
        useProblem = "";
        try {
            recipe = await add_use(id, picked, value);
            picked = "";
            qty = "";
        } except RemoteError as err {
            useProblem = err.detail;
        }
        adding = False;
    }

    async def set_qty(use: str, value: float) {
        try {
            recipe = await change_use(id, use, value);
            useProblem = "";
        } except RemoteError as err {
            useProblem = err.detail;
        }
    }

    async def drop(use: str, name: str) {
        if not window.confirm(f"Remove {name} from this recipe?") {
            return;
        }
        try {
            recipe = await remove_use(id, use);
        } except RemoteError as err {
            useProblem = err.detail;
        }
    }

    def start_edit(r: RecipeDetail) {
        editName = r.name;
        editServings = str(r.servings);
        editSteps = "\n".join(r.steps);
        editProblem = "";
        editing = True;
    }

    async def save(e: any) {
        e.preventDefault();
        count = int(float(editServings.strip() or "0"));
        if count < 1 {
            editProblem = "A recipe makes at least 1 serving.";
            return;
        }
        try {
            recipe = await update_recipe(id, editName, count, editSteps.split("\n"));
            editing = False;
        } except RemoteError as err {
            editProblem = err.detail;
        }
    }

    async def destroy {
        r = recipe;
        if r is None {
            return;
        }
        users = f" {len(r.used_in)} other recipe(s) use it and will lose it."
            if len(r.used_in) > 0
            else "";
        if not window.confirm(f"Delete {r.name}?{users}") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    if loading and recipe is None {
        return <section className="page"><Spinner label="Loading the recipe…" /></section>;
    }
    if recipe is None {
        return <section className="page">
            <ErrorBox message={"Couldn't load this recipe: " + problem} retry={load} />
            <Link to="/recipes">Back to recipes</Link>
        </section>;
    }
    r: RecipeDetail = recipe;
    used_ids = [u.target_id for u in r.uses];
    free_ingredients = [i for i in ingredients if i.id not in used_ids];
    free_recipes = [s for s in recipes if s.id != r.id and s.id not in used_ids];
    unit_hint = "";
    for i in ingredients {
        if i.id == picked {
            unit_hint = i.unit;
        }
    }
    for s in recipes {
        if s.id == picked {
            unit_hint = "servings";
        }
    }
    return <section className="page">
        <Link to="/recipes" className="back">← Recipes</Link>
        {<form className="card stack" onSubmit={save}>
            <h2>Edit recipe</h2>
            <div className="form-row">
                <label className="field grow">
                    <span>Name</span>
                    <input
                        value={editName}
                        onInput={lambda (e: any) { editName = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        type="number"
                        min="1"
                        value={editServings}
                        onInput={lambda (e: any) { editServings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps <em className="muted">(one per line)</em></span>
                <textarea
                    value={editSteps}
                    rows={8}
                    onInput={lambda (e: any) { editSteps = e.target.value; }}
                ></textarea>
            </label>
            {<ErrorBox message={editProblem} /> if editProblem != "" else None}
            <div className="actions">
                <button type="submit" className="btn btn-primary">Save</button>
                <button
                    type="button"
                    className="btn btn-ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else <div className="recipe-head">
                <div>
                    <h1>{r.name}</h1>
                    <p className="muted">Makes {r.servings} {"serving"
                            if r.servings == 1
                            else "servings"} · {money(r.cost)} for the whole recipe</p>
                </div>
                <div className="cost-badge" aria-label="Cost per serving">
                    <span className="cost-value">{money(r.cost_per_serving)}</span>
                    <span className="muted">per serving</span>
                </div>
                <div className="actions">
                    <button
                        type="button"
                        className="btn"
                        onClick={lambda { start_edit(r); }}
                    >Edit</button>
                    <button
                        type="button"
                        className="btn btn-danger-ghost"
                        onClick={destroy}
                    >Delete</button>
                </div>
            </div>}
        {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
        <div className="grid-2">
            <div className="card">
                <h2>Uses</h2>
                {<p
                    className="empty"
                >This recipe uses nothing yet. Add ingredients or other recipes below.</p>
                    if len(r.uses) == 0
                    else None}
                <ul className="uses">
                    {[
                        <UseRow
                            key={u.id + ":" + str(u.qty)}
                            u={u}
                            onQty={set_qty}
                            onRemove={drop}
                        />
                        for u in r.uses
                    ]}
                </ul>
                <form className="add-use" onSubmit={add}>
                    <label className="field grow">
                        <span>Add</span>
                        <select
                            value={picked}
                            onChange={lambda (e: any) { picked = e.target.value; }}
                        >
                            <option value="">Choose an ingredient or recipe…</option>
                            <optgroup label="Ingredients">
                                {[
                                    <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                    for i in free_ingredients
                                ]}
                            </optgroup>
                            <optgroup label="Recipes">
                                {[
                                    <option key={s.id} value={s.id}>{s.name}</option>
                                    for s in free_recipes
                                ]}
                            </optgroup>
                        </select>
                    </label>
                    <label className="field qty-field">
                        <span>
                            {"Servings"
                                if unit_hint == "servings"
                                else (
                                    "Quantity" + (" (" + unit_hint + ")" if unit_hint != "" else "")
                                )}
                        </span>
                        <input
                            inputMode="decimal"
                            value={qty}
                            placeholder="0"
                            onInput={lambda (e: any) { qty = e.target.value; }}
                        />
                    </label>
                    <button type="submit" className="btn btn-primary" disabled={adding}>
                        {"Adding…" if adding else "Add"}
                    </button>
                </form>
                {<p className="muted small">Your larder is empty. <Link
                        to="/"
                    >Add ingredients</Link> first.</p>
                    if len(ingredients) == 0
                    else None}
                {<ErrorBox message={useProblem} /> if useProblem != "" else None}
            </div>
            <div className="stack-gap">
                <div className="card">
                    <h2>Allergens</h2>
                    <AllergenList items={r.allergens} />
                    {<SubstitutesPanel
                        key={r.id}
                        recipeId={r.id}
                        allergens={[a.allergen for a in r.allergens]}
                    />
                        if len(r.allergens) > 0
                        else None}
                </div>
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No other recipe uses {r.name}.</p>
                        if len(r.used_in) == 0
                        else <ul className="used-in">
                            {[
                                <li key={u.id}>
                                    <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    <span className="muted">
                                        {" directly"
                                            if u.direct
                                            else " through " + " → ".join(u.through)}
                                    </span>
                                </li>
                                for u in r.used_in
                            ]}
                        </ul>}
                </div>
            </div>
        </div>
        <div className="card">
            <h2>Steps</h2>
            {<p className="muted">No steps yet. Use Edit to write them.</p>
                if len(r.steps) == 0
                else <ol className="steps">
                    {[<li key={str(i)}>{s}</li> for (i, s) in enumerate(r.steps)]}
                </ol>}
        </div>
    </section>;
}

impl SubstitutesPanel(recipeId: str, allergens: list[str]) -> JsxElement {
    has picked: str = allergens[0] if len(allergens) > 0 else "";
    has busy: bool = False;
    has problem: str = "";
    has asked: str = "";
    has ideas: list[Substitute] = [];

    async def ask {
        if picked == "" {
            return;
        }
        busy = True;
        problem = "";
        ideas = [];
        try {
            reply: SubstituteReply = await suggest_substitutes(recipeId, picked);
            if reply.ok {
                ideas = reply.items;
                asked = reply.allergen;
            } else {
                problem = reply.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach Larder: " + err.detail;
        }
        busy = False;
    }

    still = picked if picked in allergens else (allergens[0] if len(allergens) > 0 else "");
    return <div className="subs">
        <h3>Find substitutes with AI</h3>
        <div className="subs-ask">
            <label className="field">
                <span>Allergen to avoid</span>
                <select
                    value={still}
                    disabled={busy}
                    onChange={lambda (e: any) { picked = e.target.value; }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </label>
            <button type="button" className="btn" disabled={busy} onClick={ask}>
                {"Asking…" if busy else "Suggest substitutes"}
            </button>
        </div>
        {<Spinner label={"Finding substitutes for " + still + "…"} /> if busy else None}
        {<ErrorBox message={problem} retry={ask} /> if problem != "" and not busy else None}
        {<p className="muted">Nothing in this recipe brings in {asked}.</p>
            if asked != "" and not busy and problem == "" and len(ideas) == 0
            else None}
        {<ul className="ideas">
            {[
                <li key={str(n)} className="idea">
                    <div className="idea-swap">
                        <span className="idea-from">{i.ingredient}</span>
                        <span className="muted" aria-hidden="true"> → </span>
                        <strong>{i.replacement}</strong>
                    </div>
                    <p className="muted">{i.reason}</p>
                </li>
                for (n, i) in enumerate(ideas)
            ]}
        </ul>
            if len(ideas) > 0 and not busy
            else None}
        {<p
            className="muted small"
        >Suggestions to free this recipe of {asked}. Check labels: AI can be wrong.</p>
            if len(ideas) > 0 and not busy
            else None}
    </div>;
}
