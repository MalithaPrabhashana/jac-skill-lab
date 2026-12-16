impl page(id: str) -> JsxPage {
    has detail: RecipeDetail = RecipeDetail(id="", name="", servings=1);
    has loading: bool = True;
    has load_error: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeCard] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has add_error: str = "";
    has loop: list[str] = [];
    has adding: bool = False;
    has said: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_error: str = "";
    has use_editing: str = "";
    has use_qty: str = "";
    has sub_allergen: str = "";
    has sub_loading: bool = False;
    has sub_error: str = "";
    has subs: list[Substitute] = [];
    has subs_for: str = "";

    units = [i.unit for i in ingredients if i.id == target];
    unit_label = (units[0] if len(units) > 0 else "") if kind == "ingredient" else "servings";
    recipe_choices = [r for r in recipes if r.id != id];
    present = [t.allergen for t in detail.allergens];
    chosen_allergen = sub_allergen
        if sub_allergen in present
        else (present[0] if len(present) > 0 else "");

    async def load {
        loading = True;
        load_error = "";
        subs = [];
        sub_error = "";
        sub_allergen = "";
        try {
            got = await open_recipe(id);
            if got is None {
                missing = True;
            } else {
                detail = got;
                missing = False;
            }
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = err.detail;
        }
        loading = False;
    }

    async def refresh {
        try {
            got = await open_recipe(id);
            if got is not None {
                detail = got;
            }
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async can with [id] entry {
        await load();
    }

    def pick_kind(k: str) {
        kind = k;
        target = "";
        add_error = "";
        loop = [];
    }

    async def add(e: any) {
        e.preventDefault();
        amount = parse_number(qty);
        if target == "" {
            add_error = "Pick an ingredient." if kind == "ingredient" else "Pick a recipe.";
            return;
        }
        if amount <= 0.0 {
            add_error = "Enter a quantity more than 0.";
            return;
        }
        adding = True;
        add_error = "";
        loop = [];
        try {
            result: Saved = await add_use(id, kind, target, amount);
            if result.ok {
                said = result.message;
                target = "";
                qty = "";
                await refresh();
            } else {
                add_error = result.message;
                loop = result.loop;
            }
        } except RemoteError as err {
            add_error = err.detail;
        }
        adding = False;
    }

    def start_use_edit(u: UseLine) {
        use_editing = u.id;
        use_qty = qty_text(u.qty);
    }

    async def save_use(u: UseLine) {
        amount = parse_number(use_qty);
        if amount <= 0.0 {
            said = "Enter a quantity more than 0.";
            return;
        }
        try {
            result: Saved = await update_use(id, u.id, amount);
            said = result.message;
            use_editing = "";
            await refresh();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    async def drop_use(u: UseLine) {
        try {
            result: Saved = await remove_use(id, u.id);
            said = result.message;
            await refresh();
        } except RemoteError as err {
            said = err.detail;
        }
    }

    def start_edit {
        e_name = detail.name;
        e_servings = str(detail.servings);
        e_steps = "\n".join(detail.steps);
        edit_error = "";
        editing = True;
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = parse_number(e_servings);
        if count < 1.0 or count != float(int(count)) {
            edit_error = "Servings must be a whole number, 1 or more.";
            return;
        }
        try {
            result: Saved = await update_recipe(id, e_name, int(count), e_steps.split("\n"));
            if result.ok {
                said = result.message;
                editing = False;
                await refresh();
            } else {
                edit_error = result.message;
            }
        } except RemoteError as err {
            edit_error = err.detail;
        }
    }

    async def ask_substitutes {
        wanted = chosen_allergen;
        if wanted == "" {
            return;
        }
        sub_loading = True;
        sub_error = "";
        subs = [];
        try {
            reply: SubstituteReply = await suggest_substitutes(id, wanted);
            if reply.ok {
                subs = reply.items;
                subs_for = reply.allergen;
            } else {
                sub_error = reply.error;
            }
        } except RemoteError as err {
            sub_error = "Larder could not reach the server: " + err.detail;
        }
        sub_loading = False;
    }

    async def ask(e: any) {
        e.preventDefault();
        await ask_substitutes();
    }

    async def drop_recipe {
        warning = f"Delete {detail.name}?";
        if len(detail.used_in) > 0 {
            warning = f"{detail.name} is used in {len(detail.used_in)} other recipe(s). Deleting "
                f"it takes it out of them. Delete it?";
        }
        if not window.confirm(warning) {
            return;
        }
        try {
            await delete_recipe(id);
            navigate("/");
        } except RemoteError as err {
            said = err.detail;
        }
    }

    return <section class="page">
        <p class="crumbs"><Link to="/">← All recipes</Link></p>
        {<Spinner label="Loading the recipe…" />
            if loading
            else (
                <ErrorNote message={load_error} retry={load} />
                    if load_error != ""
                    else (
                        <Empty
                            title="This recipe isn't in your larder."
                            hint="It may have been deleted."
                        />
                            if missing
                            else <div>
                                <header class="page-head">
                                    <div>
                                        <h1>{detail.name}</h1>
                                        <p class="muted">
                                Makes {detail.servings} {"serving"
                                                if detail.servings == 1
                                                else "servings"} · uses {len(detail.uses)} {"thing"
                                                if len(detail.uses) == 1
                                                else "things"}</p>
                                    </div>
                                    <div class="actions">
                                        <button
                                            type="button"
                                            class="btn"
                                            onClick={start_edit}
                                        >Edit recipe</button>
                                        <button
                                            type="button"
                                            class="btn danger"
                                            onClick={drop_recipe}
                                        >Delete</button>
                                    </div>
                                </header>
                                {<Notice message={said} tone="info" /> if said != "" else None}
                                {<form
                                    class="card stack"
                                    onSubmit={save_edit}
                                    aria-label="Edit recipe"
                                >
                                    <h2>Edit recipe</h2>
                                    <div class="row">
                                        <label class="field grow">
                                            <span>Name</span>
                                            <input
                                                name="e_name"
                                                value={e_name}
                                                onInput={lambda (e: any) { e_name = e.target.value; }}
                                            />
                                        </label>
                                        <label class="field">
                                            <span>Servings</span>
                                            <input
                                                name="e_servings"
                                                inputmode="numeric"
                                                value={e_servings}
                                                onInput={lambda (e: any) { e_servings = e.target.value; }}
                                            />
                                        </label>
                                    </div>
                                    <label class="field">
                                        <span>Steps, one per line</span>
                                        <textarea
                                            name="e_steps"
                                            value={e_steps}
                                            onInput={lambda (e: any) { e_steps = e.target.value; }}
                                        ></textarea>
                                    </label>
                                    {<Notice message={edit_error} tone="bad" />
                                        if edit_error != ""
                                        else None}
                                    <div class="actions">
                                        <button type="submit" class="btn primary">Save</button>
                                        <button
                                            type="button"
                                            class="btn ghost"
                                            onClick={lambda { editing = False; }}
                                        >Cancel</button>
                                    </div>
                                </form>
                                    if editing
                                    else None}
                                <div class="stats">
                                    <div class="stat">
                                        <div class="stat-label">Cost per serving</div>
                                        <div class="stat-value">
                                            {money(detail.cost_per_serving)}
                                        </div>
                                    </div>
                                    <div class="stat">
                                        <div class="stat-label">Whole recipe</div>
                                        <div class="stat-value">{money(detail.total_cost)}</div>
                                    </div>
                                    <div class="stat">
                                        <div class="stat-label">Allergens</div>
                                        <div class="stat-value">{len(detail.allergens)}</div>
                                    </div>
                                    <div class="stat">
                                        <div class="stat-label">Used in</div>
                                        <div class="stat-value">{len(detail.used_in)}</div>
                                    </div>
                                </div>
                                <div class="split-wide">
                                    <div>
                                        <div class="card">
                                            <h2>What it uses</h2>
                                            {<p
                                                class="muted"
                                            >Nothing yet. Add ingredients from your larder, or other recipes such as a sauce or a dough.</p>
                                                if len(detail.uses) == 0
                                                else <div class="table-wrap">
                                                    <table class="table">
                                                        <thead>
                                                            <tr>
                                                                <th>Uses</th>
                                                                <th class="num">Quantity</th>
                                                                <th class="num">Cost</th>
                                                                <th>
                                                                    <span
                                                                        class="sr-only"
                                                                    >Actions</span>
                                                                </th>
                                                            </tr>
                                                        </thead>
                                                        <tbody>
                                                            {[
                                                                <tr>
                                                                    <td>
                                                                        {<Link
                                                                            to={"/recipe/" + u.target_id}
                                                                        >{u.name}</Link>
                                                                            if u.kind == "recipe"
                                                                            else <span>
                                                                                {u.name}
                                                                            </span>}
                                                                        <span class="kind">
                                                                            {u.kind}
                                                                        </span>
                                                                    </td>
                                                                    <td class="num">
                                                                        {<span class="row">
                                                                            <input
                                                                                aria-label={"Quantity of " + u.name}
                                                                                inputmode="decimal"
                                                                                value={use_qty}
                                                                                onInput={lambda (e: any) { use_qty = e.target.value; }}
                                                                            />
                                                                        </span>
                                                                            if use_editing == u.id
                                                                            else <span>{qty_text(
                                                                                    u.qty
                                                                                )} {u.unit}</span>}
                                                                    </td>
                                                                    <td class="num">
                                                                        {money(u.cost)}
                                                                    </td>
                                                                    <td class="row-actions">
                                                                        {<button
                                                                            type="button"
                                                                            class="btn small primary"
                                                                            onClick={lambda { save_use(u) }}
                                                                        >Save</button>
                                                                            if use_editing == u.id
                                                                            else <button
                                                                                type="button"
                                                                                class="btn small"
                                                                                onClick={lambda { start_use_edit(u); }}
                                                                            >Change</button>}
                                                                        <button
                                                                            type="button"
                                                                            class="btn small danger"
                                                                            onClick={lambda { drop_use(u) }}
                                                                        >Remove</button>
                                                                    </td>
                                                                </tr>
                                                                for u in detail.uses
                                                            ]}
                                                        </tbody>
                                                        <tfoot>
                                                            <tr>
                                                                <td>Whole recipe</td>
                                                                <td></td>
                                                                <td class="num">
                                                                    {money(detail.total_cost)}
                                                                </td>
                                                                <td></td>
                                                            </tr>
                                                        </tfoot>
                                                    </table>
                                                </div>}
                                            <form
                                                class="stack add-use"
                                                onSubmit={add}
                                                aria-label="Add what it uses"
                                            >
                                                <h3>Add to it</h3>
                                                <div
                                                    class="segmented"
                                                    role="group"
                                                    aria-label="Kind"
                                                >
                                                    <button
                                                        type="button"
                                                        class={"on" if kind == "ingredient" else ""}
                                                        aria-pressed={"true" if kind == "ingredient" else "false"}
                                                        onClick={lambda { pick_kind("ingredient"); }}
                                                    >An ingredient</button>
                                                    <button
                                                        type="button"
                                                        class={"on" if kind == "recipe" else ""}
                                                        aria-pressed={"true" if kind == "recipe" else "false"}
                                                        onClick={lambda { pick_kind("recipe"); }}
                                                    >Another recipe</button>
                                                </div>
                                                <div class="row">
                                                    <label class="field grow">
                                                        <span>
                                                            {"Ingredient"
                                                                if kind == "ingredient"
                                                                else "Recipe"}
                                                        </span>
                                                        <select
                                                            name="target"
                                                            value={target}
                                                            onChange={lambda (e: any) { target = e.target.value; }}
                                                        >
                                                            <option value="">Choose…</option>
                                                            {[
                                                                <option value={i.id}>
                                                                    {i.name + " (" + i.unit + ")"}
                                                                </option>
                                                                for i in ingredients
                                                            ]
                                                                if kind == "ingredient"
                                                                else [
                                                                    <option value={r.id}>
                                                                        {r.name}
                                                                    </option>
                                                                    for r in recipe_choices
                                                                ]}
                                                        </select>
                                                    </label>
                                                    <label class="field">
                                                        <span>
                                                            {"Quantity"
                                                                + (
                                                                    " (" + unit_label + ")"
                                                                        if unit_label != ""
                                                                        else ""
                                                                )}
                                                        </span>
                                                        <input
                                                            name="qty"
                                                            inputmode="decimal"
                                                            value={qty}
                                                            onInput={lambda (e: any) { qty = e.target.value; }}
                                                        />
                                                    </label>
                                                </div>
                                                {<p class="hint">Your larder is empty: <Link
                                                        to="/larder"
                                                    >add ingredients first</Link>.</p>
                                                    if kind == "ingredient"
                                                        and len(ingredients) == 0
                                                    else None}
                                                {<div class="notice bad" role="alert">
                                                    <p>{add_error}</p>
                                                    {<p class="small"><strong
                                                        >Loop:</strong> {" → ".join(loop)}</p>
                                                        if len(loop) > 0
                                                        else None}
                                                </div>
                                                    if add_error != ""
                                                    else None}
                                                <div class="actions">
                                                    <button
                                                        type="submit"
                                                        class="btn primary"
                                                        disabled={adding}
                                                    >{"Adding…" if adding else "Add"}</button>
                                                </div>
                                            </form>
                                        </div>
                                        <div class="card">
                                            <h2>Steps</h2>
                                            {<p class="muted">No steps written yet.</p>
                                                if len(detail.steps) == 0
                                                else <ol class="steps">
                                                    {[<li>{s}</li> for s in detail.steps]}
                                                </ol>}
                                        </div>
                                    </div>
                                    <div>
                                        <div class="card">
                                            <h2>Allergens</h2>
                                            {<p
                                                class="muted"
                                            >None of the six listed allergens, however deep it goes.</p>
                                                if len(detail.allergens) == 0
                                                else <ul class="trail">
                                                    {[
                                                        <li>
                                                            <Chips names={[t.allergen]} />
                                                            <span
                                                                class="small"
                                                            > brought in by {", ".join([
                                                                    "its own ingredients"
                                                                        if b == ""
                                                                        else b
                                                                    for b in t.brought_by
                                                                ])}</span>
                                                            <ul class="sources">
                                                                {[
                                                                    <li>
                                                                        {" → ".join(
                                                                            s.via + [s.ingredient]
                                                                        )}
                                                                    </li>
                                                                    for s in t.sources
                                                                ]}
                                                            </ul>
                                                        </li>
                                                        for t in detail.allergens
                                                    ]}
                                                </ul>}
                                        </div>
                                        <div class="card ai-box">
                                            <h2>Substitutes with AI</h2>
                                            {<p
                                                class="muted"
                                            >Nothing to replace: it has none of the listed allergens.</p>
                                                if len(detail.allergens) == 0
                                                else <form
                                                    class="stack"
                                                    onSubmit={ask}
                                                    aria-label="Ask for substitutes"
                                                >
                                                    <label class="field">
                                                        <span>Avoid this allergen</span>
                                                        <select
                                                            name="sub_allergen"
                                                            value={chosen_allergen}
                                                            onChange={lambda (e: any) { sub_allergen = e.target.value; }}
                                                        >
                                                            {[
                                                                <option value={a}>{a}</option>
                                                                for a in present
                                                            ]}
                                                        </select>
                                                    </label>
                                                    <button
                                                        type="submit"
                                                        class="btn primary"
                                                        disabled={sub_loading}
                                                    >
                                                        {"Asking AI…"
                                                            if sub_loading
                                                            else "Suggest substitutes"}
                                                    </button>
                                                </form>}
                                            {<Spinner label="AI is thinking of substitutes…" />
                                                if sub_loading
                                                else None}
                                            {<ErrorNote
                                                message={sub_error}
                                                retry={ask_substitutes}
                                            />
                                                if sub_error != "" and not sub_loading
                                                else None}
                                            {<div class="subs">
                                                <p
                                                    class="small muted"
                                                >Instead of what brings in {subs_for}:</p>
                                                {[
                                                    <div class="suggestion">
                                                        <div
                                                            class="suggestion-title"
                                                        >{s.replaces} → {s.suggestion}</div>
                                                        <div
                                                            class="small muted"
                                                        >in {s.found_in}</div>
                                                        <p class="small">{s.reason}</p>
                                                    </div>
                                                    for s in subs
                                                ]}
                                            </div>
                                                if len(subs) > 0 and not sub_loading
                                                else None}
                                        </div>
                                        <div class="card">
                                            <h2>Used in</h2>
                                            {<p class="muted">No other recipe uses this one.</p>
                                                if len(detail.used_in) == 0
                                                else <ul class="plain-list">
                                                    {[
                                                        <li>
                                                            <Link to={"/recipe/" + u.id}>
                                                                {u.name}
                                                            </Link>
                                                            <span class="muted small">
                                                                {" · directly"
                                                                    if u.direct
                                                                    else " · through another recipe"}
                                                            </span>
                                                        </li>
                                                        for u in detail.used_in
                                                    ]}
                                                </ul>}
                                        </div>
                                    </div>
                                </div>
                            </div>
                    )
            )}
    </section>;
}
