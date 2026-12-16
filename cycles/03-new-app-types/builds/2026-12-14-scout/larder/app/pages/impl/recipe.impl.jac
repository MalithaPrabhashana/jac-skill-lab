impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has failure: str = "";
    has missing: bool = False;
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeSummary] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has problem: str = "";
    has told: str = "";
    has busy: bool = False;
    has editing: bool = False;
    has draft_name: str = "";
    has draft_servings: str = "";
    has draft_steps: str = "";
    has sub_allergen: str = "";
    has sub_busy: bool = False;
    has sub_error: str = "";
    has sub_reply: SubstituteReply | None = None;

    async def load {
        failure = "";
        try {
            got: RecipeDetail | None = await get_recipe(id);
            ings: list[IngredientInfo] = await list_ingredients();
            recs: list[RecipeSummary] = await list_recipes();
            detail = got;
            missing = got is None;
            ingredients = ings;
            recipes = recs;
        } except RemoteError as err {
            failure = f"Couldn't load this recipe: {err.detail}";
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        detail = None;
        told = "";
        problem = "";
        editing = False;
        kind = "ingredient";
        target = "";
        qty = "";
        sub_allergen = "";
        sub_error = "";
        sub_reply = None;
        await load();
    }

    def start_edit {
        if detail is not None {
            draft_name = detail.name;
            draft_servings = str(detail.servings);
            draft_steps = "\n".join(detail.steps);
            editing = True;
        }
    }

    async def save_details(e: any) {
        e.preventDefault();
        problem = "";
        count = parseInt(draft_servings);
        if isNaN(count) or count < 1 {
            problem = "Servings must be a whole number of at least 1.";
            return;
        }
        busy = True;
        try {
            done: Outcome = await save_recipe(id, draft_name, count, draft_steps.split("\n"));
            if done.ok {
                told = done.message;
                editing = False;
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        busy = False;
    }

    async def add(e: any) {
        e.preventDefault();
        problem = "";
        told = "";
        amount = parseFloat(qty);
        if target == "" {
            problem = "Pick what the recipe uses.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            problem = "Enter a quantity above zero.";
            return;
        }
        busy = True;
        try {
            done: Outcome = await add_use(id, kind, target, amount);
            if done.ok {
                told = done.message;
                target = "";
                qty = "";
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't add it: {err.detail}";
        }
        busy = False;
    }

    async def take_out(line: UseLine) {
        problem = "";
        told = "";
        try {
            done: Outcome = await remove_use(id, line.kind, line.id);
            if done.ok {
                told = done.message;
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't remove it: {err.detail}";
        }
    }

    async def ask_substitutes {
        if sub_allergen == "" {
            sub_error = "Pick an allergen first.";
            return;
        }
        sub_busy = True;
        sub_error = "";
        sub_reply = None;
        try {
            reply: SubstituteReply = await suggest_substitutes(id, sub_allergen);
            if reply.ok {
                sub_reply = reply;
            } else {
                sub_error = reply.error;
            }
        } except RemoteError as err {
            sub_error = f"Couldn't reach Larder: {err.detail}";
        }
        sub_busy = False;
    }

    async def drop {
        if detail is None or not window.confirm(f"Delete {detail.name}?") {
            return;
        }
        try {
            done: Outcome = await delete_recipe(id);
            if done.ok {
                navigate("/");
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't delete: {err.detail}";
        }
    }

    def pick_kind(to: str) {
        kind = to;
        target = "";
    }

    if loading {
        return <Spinner label="Loading recipe…" />;
    }
    if failure != "" {
        return <ErrorBox message={failure} onRetry={load} />;
    }
    if missing or detail is None {
        return <section className="stack">
            <h1>Recipe not found</h1>
            <p className="muted">It may have been deleted. <Link to="/">Back to recipes</Link></p>
        </section>;
    }

    d = detail;

    def routes(a: str) -> list[list[str]] {
        order: list[str] = [];
        found: dict[str, list[str]] = {};
        for src in d.allergens {
            if src.allergen == a {
                way = " → ".join(src.path);
                if way not in found {
                    order.append(way);
                    found[way] = [];
                }
                if src.ingredient not in found[way] {
                    found[way].append(src.ingredient);
                }
            }
        }
        return [[way, ", ".join(found[way])] for way in order];
    }
    present = [
        a
        for a in ["gluten", "dairy", "egg", "nuts", "soy", "fish"]
        if len([s for s in d.allergens if s.allergen == a]) > 0
    ];
    options = [
        <option key={i.id} value={i.id}>{f"{i.name} ({i.unit})"}</option>
        for i in ingredients
    ]
        if kind == "ingredient"
        else [
            <option key={r.id} value={r.id}>{f"{r.name} (makes {r.servings})"}</option>
            for r in recipes
            if r.id != id
        ];
    picked_unit = ([i.unit for i in ingredients if i.id == target] + ["unit"])[0]
        if kind == "ingredient"
        else "servings";

    header = <div className="row between wrap">
        <div className="head">
            <Link to="/" className="muted">← Recipes</Link>
            <h1>{d.name}</h1>
            <div className="stats">
                <div className="stat">
                    <b>{money(d.cost_per_serving)}</b>
                    <span className="muted">per serving</span>
                </div>
                <div className="stat">
                    <b>{d.servings}</b>
                    <span className="muted">serving{"" if d.servings == 1 else "s"}</span>
                </div>
                <div className="stat">
                    <b>{money(d.total_cost)}</b>
                    <span className="muted">whole recipe</span>
                </div>
            </div>
        </div>
        <div className="row">
            <button className="btn" onClick={start_edit}>Edit details</button>
            <button className="btn danger" onClick={drop}>Delete</button>
        </div>
    </div>;

    edit_form = <form className="card stack" onSubmit={save_details}>
        <h2>Edit details</h2>
        <div className="row wrap">
            <label className="field grow">Name<input
                    value={draft_name}
                    onInput={lambda (e: any) { draft_name = e.target.value; }}
                /></label>
            <label className="field">Servings<input
                    className="small"
                    type="number"
                    min="1"
                    value={draft_servings}
                    onInput={lambda (e: any) { draft_servings = e.target.value; }}
                /></label>
        </div>
        <label className="field">Steps, one per line<textarea
                rows={8}
                value={draft_steps}
                onInput={lambda (e: any) { draft_steps = e.target.value; }}
            /></label>
        <div className="row">
            <button className="btn primary" type="submit" disabled={busy}>
                {"Saving…" if busy else "Save"}
            </button>
            <button
                className="btn ghost"
                type="button"
                onClick={lambda { editing = False; }}
            >Cancel</button>
        </div>
    </form>;

    uses_card = <div className="card stack">
        <h2>Uses</h2>
        {<p
            className="muted"
        >Nothing yet. Add ingredients, or other recipes such as a sauce or a dough.</p>
            if len(d.uses) == 0
            else <div className="table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Item</th>
                            <th className="num">Quantity</th>
                            <th className="num">Cost</th>
                            <th>Allergens</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={u.kind + u.id}>
                                <td>
                                    {<span>{u.name}</span>
                                        if u.kind == "ingredient"
                                        else <span><Link to={f"/recipe/{u.id}"}>
                                                {u.name}
                                            </Link> <span className="pill">recipe</span></span>}
                                </td>
                                <td className="num">{qty_text(u.qty)} {u.unit}</td>
                                <td className="num">{money(u.cost)}</td>
                                <td><AllergenTags names={u.allergens} /></td>
                                <td className="actions">
                                    <button
                                        className="btn small danger"
                                        onClick={lambda { take_out(u) }}
                                        title="Remove"
                                    >✕</button>
                                </td>
                            </tr>
                            for u in d.uses
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <td>Total</td>
                            <td />
                            <td className="num">{money(d.total_cost)}</td>
                            <td colSpan={2} />
                        </tr>
                    </tfoot>
                </table>
            </div>}
        {<p className="muted">No price yet for: {", ".join(d.unpriced)}. Set one in the <Link
                to="/larder"
            >larder</Link>.</p>
            if len(d.unpriced) > 0
            else None}
        <form className="row wrap" onSubmit={add}>
            <label className="field">Add
                <select value={kind} onChange={lambda (e: any) { pick_kind(e.target.value); }}>
                    <option value="ingredient">Ingredient</option>
                    <option value="recipe">Recipe</option>
                </select></label>
            <label className="field grow">
                {"Ingredient" if kind == "ingredient" else "Recipe"}
                <select value={target} onChange={lambda (e: any) { target = e.target.value; }}>
                    <option value="">Choose…</option>
                    {options}
                </select>
            </label>
            <label className="field">Quantity ({picked_unit})
                <input
                    className="small"
                    inputMode="decimal"
                    value={qty}
                    onInput={lambda (e: any) { qty = e.target.value; }}
                /></label>
            <button className="btn primary" type="submit" disabled={busy}>Add</button>
        </form>
        {<p className="muted">Your larder is empty: <Link
                to="/larder"
            >add ingredients</Link> first.</p>
            if kind == "ingredient" and len(ingredients) == 0
            else None}
    </div>;

    allergen_card = <div className="card stack">
        <h2>Allergens</h2>
        {<p className="muted">None of the six tracked allergens, at any depth.</p>
            if len(present) == 0
            else <ul className="list">
                {[
                    <li key={a}>
                        <span className={"tag a-" + a}>{a}</span>
                        <div className="grow stack tight">
                            {[
                                <div key={g[0]}>
                                    <b>{"directly" if g[0] == "" else "via " + g[0]}</b>
                                    <span className="muted"> · {g[1]}</span>
                                </div>
                                for g in routes(a)
                            ]}
                        </div>
                    </li>
                    for a in present
                ]}
            </ul>}
    </div>;

    sub_card = <div className="card stack">
        <div className="row between wrap"><h2>Substitutes</h2><span className="pill">AI</span></div>
        {<p className="muted">This recipe contains none of the tracked allergens.</p>
            if len(present) == 0
            else <div className="row wrap">
                <label className="field grow">Avoid
                    <select
                        value={sub_allergen}
                        onChange={lambda (e: any) {
                            sub_allergen = e.target.value;
                            sub_reply = None;
                            sub_error = "";
                        }}
                        disabled={sub_busy}
                    >
                        <option value="">Choose an allergen…</option>
                        {[<option key={a} value={a}>{a}</option> for a in present]}
                    </select></label>
                <button
                    className="btn primary"
                    onClick={ask_substitutes}
                    disabled={sub_busy or sub_allergen == ""}
                >{"Asking…" if sub_busy else "✨ Suggest substitutes"}</button>
            </div>}
        {<Spinner label="AI is thinking of substitutes…" /> if sub_busy else None}
        {<ErrorBox message={sub_error} onRetry={ask_substitutes} /> if sub_error != "" else None}
        {<div className="stack">
            <p className="muted">
                {f"{sub_reply.allergen} comes from: " + ", ".join(sub_reply.sources)}
            </p>
            {<p className="muted">The AI had no suggestions this time. Try again.</p>
                if len(sub_reply.suggestions) == 0
                else None}
            {[
                <div key={f"{k}"} className="suggestion">
                    <div><b>{s.replaces}</b> → <b>{s.suggestion}</b></div>
                    <div className="muted">{s.reason}</div>
                </div>
                for (k, s) in enumerate(sub_reply.suggestions)
            ]}
        </div>
            if sub_reply is not None
            else None}
    </div>;

    used_card = <div className="card stack">
        <h2>Used in</h2>
        {<p className="muted">No other recipe uses this one.</p>
            if len(d.used_in) == 0
            else <ul className="list">
                {[
                    <li key={u.id}>
                        <Link to={f"/recipe/{u.id}"}>{u.name}</Link>
                        <span className="muted">
                            {"directly" if u.direct else " → ".join(u.path)}
                        </span>
                    </li>
                    for u in d.used_in
                ]}
            </ul>}
    </div>;

    steps_card = <div className="card stack">
        <h2>Steps</h2>
        {<p className="muted">No steps yet. Use “Edit details” to write them.</p>
            if len(d.steps) == 0
            else <ol className="steps">
                {[<li key={n}>{s}</li> for (n, s) in enumerate(d.steps)]}
            </ol>}
    </div>;

    return <section className="stack">
        {header}
        <Notice message={told} />
        {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
        {edit_form if editing else None}
        <div className="two-col">
            <div className="stack">{uses_card}{steps_card}</div>
            <div className="stack">{allergen_card}{sub_card}{used_card}</div>
        </div>
    </section>;
}
