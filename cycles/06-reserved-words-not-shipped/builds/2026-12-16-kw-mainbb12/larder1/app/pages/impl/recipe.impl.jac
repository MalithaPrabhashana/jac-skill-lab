impl UseRow(u: UseView, onRemove: Callable[[UseView], Coroutine[any, any, None]]) -> JsxElement {
    return <li class="list-row">
        <div class="grow">
            <div class="title">
                {<Link to={"/recipe/" + u.target_id}>{u.name}</Link>
                    if u.kind == "recipe"
                    else u.name}
                {" "}
                {<span class="badge">recipe</span> if u.kind == "recipe" else None}
            </div>
            <div class="muted small">{qty_text(u.qty)} {(
                    ("serving" if u.qty == 1 else "servings") if u.kind == "recipe" else u.unit
                )} · {money(u.cost)}</div>
        </div>
        <div class="chips">{[<span class="chip">{a}</span> for a in u.allergens]}</div>
        <button
            class="btn small ghost danger"
            onClick={lambda { onRemove(u) }}
            aria-label={"Remove " + u.name}
        >Remove</button>
    </li>;
}

impl AllergenBlock(info: AllergenInfo) -> JsxElement {
    return <div class="allergen-block">
        <div class="row center">
            <span class="chip">{info.allergen}</span>
            <span class="small muted">
                {"Brought in by " + ", ".join(info.via) if len(info.via) > 0 else ""}
                {(" and its own ingredients" if len(info.via) > 0 else "From its own ingredients")
                    if info.in_own
                    else ""}
            </span>
        </div>
        <ul class="trace">
            {[
                <li>
                    <strong>{s.ingredient}</strong>
                    {" — in " + " › ".join(s.path) if len(s.path) > 0 else " — used directly"}
                </li>
                for s in info.sources
            ]}
        </ul>
    </div>;
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail = RecipeDetail(
        id="",
        name="",
        servings=1,
        steps=[],
        uses=[],
        batch_cost=0.0,
        cost_per_serving=0.0,
        allergens=[],
        used_in=[],
    );
    has loaded: bool = False;
    has loading: bool = True;
    has error: str = "";
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has use_problem: str = "";
    has adding: bool = False;
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_problem: str = "";
    has action_problem: str = "";
    has sub_allergen: str = "";
    has subs: list[Substitute] = [];
    has sub_loading: bool = False;
    has sub_error: str = "";
    has sub_for: str = "";

    options = [(v.id, v.name + " (" + v.unit + ")") for v in ingredients]
        if kind == "ingredient"
        else [(r.id, r.name + " (servings)") for r in recipes if r.id != id];
    unit_label = ([v.unit for v in ingredients if v.id == target] + [""])[0]
        if kind == "ingredient"
        else "servings";

    async def load {
        loading = True;
        error = "";
        try {
            detail = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
            loaded = True;
        } except RemoteError as err {
            error = "Couldn't load this recipe: " + err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        loaded = False;
        editing = False;
        target = "";
        qty = "";
        use_problem = "";
        sub_allergen = "";
        subs = [];
        sub_error = "";
        sub_for = "";
        await load();
    }

    async def ask_substitutes {
        chosen = sub_allergen
            if sub_allergen != ""
            else (detail.allergens[0].allergen if len(detail.allergens) > 0 else "");
        if chosen == "" {
            return;
        }
        sub_allergen = chosen;
        sub_error = "";
        sub_loading = True;
        subs = [];
        try {
            subs = await suggest_substitutes(id, chosen);
            sub_for = chosen;
        } except RemoteError as err {
            sub_error = err.detail;
        }
        sub_loading = False;
    }

    async def add(e: any) {
        e.preventDefault();
        use_problem = "";
        amount = parseFloat(qty);
        if target == "" {
            use_problem = "Pick what the recipe uses.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            use_problem = "Enter a quantity more than 0.";
            return;
        }
        adding = True;
        try {
            detail = await add_use(id, kind, target, amount);
            target = "";
            qty = "";
            recipes = await list_recipes();
        } except RemoteError as err {
            use_problem = err.detail;
        }
        adding = False;
    }

    async def drop_use(u: UseView) {
        use_problem = "";
        try {
            detail = await remove_use(id, u.kind, u.target_id);
        } except RemoteError as err {
            use_problem = err.detail;
        }
    }

    def start_edit {
        e_name = detail.name;
        e_servings = str(detail.servings);
        e_steps = "\n".join(detail.steps);
        edit_problem = "";
        editing = True;
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_problem = "";
        count = parseInt(e_servings);
        if isNaN(count) or count < 1 {
            edit_problem = "Servings must be a whole number of 1 or more.";
            return;
        }
        try {
            detail = await update_recipe(id, e_name, count, e_steps.split("\n"));
            editing = False;
        } except RemoteError as err {
            edit_problem = err.detail;
        }
    }

    async def drop_recipe {
        action_problem = "";
        if not window.confirm(f"Delete {detail.name}?") {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/recipes");
        } except RemoteError as err {
            action_problem = err.detail;
        }
    }

    return <div class="page">
        {<ErrorNote message={error} onRetry={load} /> if error != "" else None}
        {<ErrorNote message={action_problem} /> if action_problem != "" else None}
        {<Spinner label="Loading recipe" /> if loading and not loaded else None}
        {<div>
            <div class="page-head row between">
                <div>
                    <p class="small muted"><Link to="/recipes">← Recipes</Link></p>
                    <h1>{detail.name}</h1>
                    <p class="muted">Makes {detail.servings} {"serving"
                            if detail.servings == 1
                            else "servings"}</p>
                </div>
                <div class="row center">
                    <button class="btn" onClick={start_edit}>Edit</button>
                    <button class="btn ghost danger" onClick={drop_recipe}>Delete</button>
                </div>
            </div>
            <div class="stats card">
                <div class="stat">
                    <div class="label">Cost per serving</div>
                    <div class="value" data-test="cost-per-serving">
                        {money(detail.cost_per_serving)}
                    </div>
                </div>
                <div class="stat">
                    <div class="label">Whole recipe</div>
                    <div class="value">{money(detail.batch_cost)}</div>
                </div>
                <div class="stat">
                    <div class="label">Allergens</div>
                    <div class="chips">
                        {[<span class="chip">{a.allergen}</span> for a in detail.allergens]}
                        {<span class="chip ok">none</span> if len(detail.allergens) == 0 else None}
                    </div>
                </div>
            </div>
            <div class="grid-main" style="margin-top: 1.25rem">
                <div class="col">
                    {<form class="card stack" onSubmit={save_edit}>
                        <h2>Edit recipe</h2>
                        <label class="field">
                            <span>Name</span>
                            <input
                                name="edit-name"
                                value={e_name}
                                onInput={lambda (e: any) { e_name = e.target.value; }}
                            />
                        </label>
                        <label class="field">
                            <span>Servings it makes</span>
                            <input
                                name="edit-servings"
                                type="number"
                                min="1"
                                value={e_servings}
                                onInput={lambda (e: any) { e_servings = e.target.value; }}
                            />
                        </label>
                        <label class="field">
                            <span>Steps, one per line</span>
                            <textarea
                                name="edit-steps"
                                rows="6"
                                value={e_steps}
                                onInput={lambda (e: any) { e_steps = e.target.value; }}
                            ></textarea>
                        </label>
                        {<ErrorNote message={edit_problem} /> if edit_problem != "" else None}
                        <div class="row">
                            <button class="btn primary" type="submit">Save</button>
                            <button
                                class="btn ghost"
                                type="button"
                                onClick={lambda { editing = False; }}
                            >Cancel</button>
                        </div>
                    </form>
                        if editing
                        else None}
                    <section class="card">
                        <h2>What it uses</h2>
                        {<p class="empty">Nothing yet. Add ingredients or other recipes below.</p>
                            if len(detail.uses) == 0
                            else None}
                        <ul class="list">
                            {[<UseRow u={u} onRemove={drop_use} /> for u in detail.uses]}
                        </ul>
                        <form class="stack add-use" onSubmit={add}>
                            <h3>Add to this recipe</h3>
                            <div class="row">
                                <label class="field">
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
                                <label class="field grow">
                                    <span>
                                        {"Ingredient" if kind == "ingredient" else "Recipe"}
                                    </span>
                                    <select
                                        name="use-target"
                                        value={target}
                                        onChange={lambda (e: any) { target = e.target.value; }}
                                    >
                                        <option value="">Choose…</option>
                                        {[<option value={o[0]}>{o[1]}</option> for o in options]}
                                    </select>
                                </label>
                                <label class="field">
                                    <span>
                                        {"Quantity"
                                            + (" (" + unit_label + ")" if unit_label != "" else "")}
                                    </span>
                                    <input
                                        name="use-qty"
                                        inputmode="decimal"
                                        value={qty}
                                        placeholder="0"
                                        onInput={lambda (e: any) { qty = e.target.value; }}
                                    />
                                </label>
                                <button class="btn primary" type="submit" disabled={adding}>
                                    {"Adding…" if adding else "Add"}
                                </button>
                            </div>
                            {<p class="hint">Your larder has no ingredients yet. <Link
                                    to="/"
                                >Add some</Link>.</p>
                                if kind == "ingredient" and len(ingredients) == 0
                                else None}
                            {<ErrorNote message={use_problem} /> if use_problem != "" else None}
                        </form>
                    </section>
                    <section class="card">
                        <h2>Steps</h2>
                        {<p class="muted">No steps written yet.</p>
                            if len(detail.steps) == 0
                            else None}
                        <ol class="steps">{[<li>{s}</li> for s in detail.steps]}</ol>
                    </section>
                </div>
                <div class="col">
                    <section class="card">
                        <h2>Allergens</h2>
                        <p
                            class="small muted"
                        >Every allergen it contains, however deep, and which used recipe brings it in.</p>
                        {<p class="notice">No allergens found in anything it uses.</p>
                            if len(detail.allergens) == 0
                            else None}
                        {[<AllergenBlock info={a} /> for a in detail.allergens]}
                    </section>
                    {<section class="card stack">
                        <h2>Substitutes with AI</h2>
                        <p
                            class="small muted"
                        >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
                        <div class="row">
                            <label class="field grow">
                                <span>Allergen</span>
                                <select
                                    name="sub-allergen"
                                    value={sub_allergen if sub_allergen != "" else detail.allergens[0].allergen}
                                    onChange={lambda (e: any) { sub_allergen = e.target.value; }}
                                >
                                    {[
                                        <option value={a.allergen}>{a.allergen}</option>
                                        for a in detail.allergens
                                    ]}
                                </select>
                            </label>
                            <button
                                class="btn primary"
                                type="button"
                                onClick={ask_substitutes}
                                disabled={sub_loading}
                            >{"Asking…" if sub_loading else "Suggest substitutes"}</button>
                        </div>
                        {<Spinner label="AI is thinking of substitutes" /> if sub_loading else None}
                        {<ErrorNote message={sub_error} onRetry={ask_substitutes} />
                            if sub_error != ""
                            else None}
                        {<p class="small muted">Without {sub_for}:</p>
                            if sub_for != "" and len(subs) > 0
                            else None}
                        <div>
                            {[
                                <div class="suggestion">
                                    <div class="swap">{x.ingredient} → {x.substitute}</div>
                                    <div class="small muted">{x.reason}</div>
                                </div>
                                for x in subs
                            ]}
                        </div>
                    </section>
                        if len(detail.allergens) > 0
                        else None}
                    <section class="card">
                        <h2>Used in</h2>
                        {<p class="muted small">No recipe uses this one.</p>
                            if len(detail.used_in) == 0
                            else None}
                        <ul class="list">
                            {[
                                <li class="list-row">
                                    <div class="grow title">
                                        <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                    </div>
                                    <span class="badge">
                                        {"directly" if u.direct else "through another recipe"}
                                    </span>
                                </li>
                                for u in detail.used_in
                            ]}
                        </ul>
                    </section>
                </div>
            </div>
        </div>
            if loaded
            else None}
    </div>;
}
