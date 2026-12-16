impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has failure: str = "";
    has larder: list[IngredientInfo] = [];
    has recipes: list[RecipeInfo] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has note: str = "";
    has note_ok: bool = True;
    has loop: list[str] = [];
    has busy: bool = False;
    has editing: bool = False;
    has ename: str = "";
    has eservings: str = "";
    has esteps: str = "";
    has change_key: str = "";
    has change_qty: str = "";
    has swap_for: str = "";
    has swap_busy: bool = False;
    has swap_error: str = "";
    has swaps: SwapResult | None = None;

    async def ask_swaps {
        picked = swap_for;
        if picked == "" and detail is not None and len(detail.allergens) > 0 {
            picked = detail.allergens[0].allergen;
            swap_for = picked;
        }
        if picked == "" {
            return;
        }
        swap_busy = True;
        swap_error = "";
        swaps = None;
        try {
            res: SwapResult = await suggest_substitutes(id, picked);
            if res.ok {
                swaps = res;
            } else {
                swap_error = res.error;
            }
        } except RemoteError as err {
            swap_error = "Couldn't reach the server: " + str(err.detail);
        }
        swap_busy = False;
    }

    async def refresh {
        detail = await recipe_detail(id);
        larder = await list_ingredients();
        recipes = await list_recipes();
    }

    async def load {
        loading = True;
        failure = "";
        try {
            await refresh();
        } except RemoteError as err {
            failure = "Couldn't load this recipe: " + str(err.detail);
        }
        loading = False;
    }

    async can with [id] entry {
        swaps = None;
        swap_error = "";
        swap_for = "";
        editing = False;
        note = "";
        loop = [];
        await load();
    }

    def tell(res: Outcome) {
        note = res.message;
        note_ok = res.ok;
        loop = res.loop;
    }

    async def add_use(e: any) {
        e.preventDefault();
        if target == "" {
            note = "Pick an ingredient or a recipe to use.";
            note_ok = False;
            loop = [];
            return;
        }
        amount_used = 0.0;
        try {
            amount_used = float(qty.strip());
        } except ValueError {
            note = "The quantity must be a number.";
            note_ok = False;
            loop = [];
            return;
        }
        busy = True;
        try {
            res: Outcome = await put_use(id, kind, target, amount_used);
            tell(res);
            if res.ok {
                target = "";
                qty = "";
                await refresh();
            }
        } except RemoteError as err {
            note = "Couldn't add it: " + str(err.detail);
            note_ok = False;
            loop = [];
        }
        busy = False;
    }

    async def drop(line: UseLine) {
        try {
            res: Outcome = await remove_use(id, line.kind, line.id);
            tell(res);
            await refresh();
        } except RemoteError as err {
            note = "Couldn't remove it: " + str(err.detail);
            note_ok = False;
        }
    }

    def start_change(line: UseLine) {
        change_key = line.kind + ":" + line.id;
        change_qty = amount(line.qty);
    }

    async def save_change(line: UseLine) {
        amount_used = 0.0;
        try {
            amount_used = float(change_qty.strip());
        } except ValueError {
            note = "The quantity must be a number.";
            note_ok = False;
            return;
        }
        try {
            res: Outcome = await put_use(id, line.kind, line.id, amount_used);
            tell(res);
            if res.ok {
                change_key = "";
                await refresh();
            }
        } except RemoteError as err {
            note = "Couldn't save it: " + str(err.detail);
            note_ok = False;
        }
    }

    def start_edit {
        if detail is not None {
            ename = detail.name;
            eservings = str(detail.servings);
            esteps = "\n".join(detail.steps);
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        count = 0;
        try {
            count = int(eservings.strip());
        } except ValueError {
            note = "Servings must be a whole number.";
            note_ok = False;
            return;
        }
        try {
            res: Outcome = await update_recipe(id, ename, count, esteps.split("\n"));
            tell(res);
            if res.ok {
                editing = False;
                await refresh();
            }
        } except RemoteError as err {
            note = "Couldn't save it: " + str(err.detail);
            note_ok = False;
        }
    }

    async def remove_recipe {
        if detail is None {
            return;
        }
        if not window.confirm(f"Delete {detail.name}?") {
            return;
        }
        try {
            res: Outcome = await delete_recipe(id);
            if res.ok {
                navigate("/recipes");
            } else {
                tell(res);
            }
        } except RemoteError as err {
            note = "Couldn't delete it: " + str(err.detail);
            note_ok = False;
        }
    }

    def pick_kind(k: str) {
        kind = k;
        target = "";
    }

    unit_label = "";
    if kind == "recipe" {
        unit_label = "servings";
    } else {
        chosen = [i for i in larder if i.id == target];
        unit_label = chosen[0].unit if len(chosen) > 0 else "unit";
    }
    other_recipes = [r for r in recipes if r.id != id];

    if loading and detail is None {
        return <section className="page"><Spinner label="Loading recipe…" /></section>;
    }
    if failure != "" {
        return <section className="page"><ErrorNote message={failure} onRetry={load} /></section>;
    }
    if detail is None {
        return <section className="page">
            <div className="card">
                <h1>Recipe not found</h1>
                <p className="muted">It may have been deleted, or it isn't one of yours.</p>
                <Link to="/recipes" className="btn">Back to recipes</Link>
            </div>
        </section>;
    }

    d: RecipeDetail = detail;

    return <section className="page">
        <div className="page-head">
            <div>
                <p className="muted small"><Link to="/recipes">Recipes</Link> / {d.name}</p>
                <h1>{d.name}</h1>
                <p className="muted">Makes {d.servings} {"serving"
                        if d.servings == 1
                        else "servings"}</p>
            </div>
            <div className="row">
                <button type="button" className="btn" onClick={start_edit}>Edit details</button>
                <button
                    type="button"
                    className="btn ghost danger"
                    onClick={remove_recipe}
                >Delete</button>
            </div>
        </div>
        <div className="stats">
            <div className="stat">
                <div className="label">Cost per serving</div>
                <div className="value">{money(d.cost_per_serving)}</div>
            </div>
            <div className="stat">
                <div className="label">Whole recipe</div>
                <div className="value">{money(d.total_cost)}</div>
            </div>
            <div className="stat">
                <div className="label">Allergens</div>
                <div className="value">{len(d.allergens)}</div>
            </div>
            <div className="stat">
                <div className="label">Used in</div>
                <div className="value">{len(d.used_in)}</div>
            </div>
        </div>
        {<div className={"notice " + ("good" if note_ok else "bad")} role="status">
            <div>{note}</div>
            {<div className="loop" aria-label="The loop">
                {[
                    <span key={str(n)} className="loop-part">
                        {<span className="arrow">→</span> if n > 0 else None}
                        <span className="step">{part}</span>
                    </span>
                    for (n, part) in enumerate(loop)
                ]}
            </div>
                if len(loop) > 0
                else None}
        </div>
            if note != ""
            else None}
        {<form className="card stack" onSubmit={save_edit} aria-label="Edit recipe">
            <h2>Edit details</h2>
            <div className="row">
                <label className="field grow">
                    <span>Name</span>
                    <input value={ename} onInput={lambda (e: any) { ename = e.target.value; }} />
                </label>
                <label className="field">
                    <span>Servings</span>
                    <input
                        inputMode="numeric"
                        value={eservings}
                        onInput={lambda (e: any) { eservings = e.target.value; }}
                    />
                </label>
            </div>
            <label className="field">
                <span>Steps <em className="muted">(one per line)</em></span>
                <textarea
                    rows={6}
                    value={esteps}
                    onInput={lambda (e: any) { esteps = e.target.value; }}
                ></textarea>
            </label>
            <div className="row">
                <button type="submit" className="btn primary">Save</button>
                <button
                    type="button"
                    className="btn ghost"
                    onClick={lambda { editing = False; }}
                >Cancel</button>
            </div>
        </form>
            if editing
            else None}
        <div className="grid wide-left">
            <div>
                <div className="card">
                    <div className="card-head">
                        <h2>Uses <span className="count">{len(d.uses)}</span></h2>
                    </div>
                    {<p
                        className="empty"
                    >This recipe doesn't use anything yet. Add an ingredient or another recipe below.</p>
                        if len(d.uses) == 0
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr><th>What</th><th>Quantity</th><th>Cost</th><th></th></tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={u.kind + u.id}>
                                            <td>
                                                <span className={"kind " + u.kind}>{u.kind}</span>
                                                {" "}
                                                {<Link to={"/recipe/" + u.id} className="strong">
                                                    {u.name}
                                                </Link>
                                                    if u.kind == "recipe"
                                                    else <span className="strong">{u.name}</span>}
                                            </td>
                                            <td className="num">
                                                {<span className="row center"><input
                                                        className="qty-input"
                                                        aria-label={"Quantity of " + u.name}
                                                        value={change_qty}
                                                        onInput={lambda (e: any) { change_qty = e.target.value; }}
                                                    /> <span>{u.unit}</span></span>
                                                    if change_key == u.kind + ":" + u.id
                                                    else <span>{amount(u.qty)} {u.unit}</span>}
                                            </td>
                                            <td className="num">{money(u.cost)}</td>
                                            <td className="actions">
                                                {<button
                                                    type="button"
                                                    className="btn small primary"
                                                    onClick={lambda { save_change(u) }}
                                                >Save</button>
                                                    if change_key == u.kind + ":" + u.id
                                                    else <button
                                                        type="button"
                                                        className="btn small ghost"
                                                        onClick={lambda { start_change(u); }}
                                                    >Change</button>}
                                                <button
                                                    type="button"
                                                    className="btn small ghost danger"
                                                    onClick={lambda { drop(u) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for u in d.uses
                                    ]}
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <td>Total</td>
                                        <td></td>
                                        <td className="num">{money(d.total_cost)}</td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>}
                    <form className="add-use" onSubmit={add_use} aria-label="Add a use">
                        <h3>Add to this recipe</h3>
                        <div className="seg small-seg" role="tablist">
                            <button
                                type="button"
                                role="tab"
                                className={"seg-btn" + (" on" if kind == "ingredient" else "")}
                                onClick={lambda { pick_kind("ingredient"); }}
                            >Ingredient</button>
                            <button
                                type="button"
                                role="tab"
                                className={"seg-btn" + (" on" if kind == "recipe" else "")}
                                onClick={lambda { pick_kind("recipe"); }}
                            >Another recipe</button>
                        </div>
                        <div className="row">
                            <label className="field grow">
                                <span>{"Ingredient" if kind == "ingredient" else "Recipe"}</span>
                                <select
                                    value={target}
                                    onChange={lambda (e: any) { target = e.target.value; }}
                                >
                                    <option value="">
                                        {"Choose an ingredient…"
                                            if kind == "ingredient"
                                            else "Choose a recipe…"}
                                    </option>
                                    {[
                                        <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                        for i in larder
                                    ]
                                        if kind == "ingredient"
                                        else [
                                            <option key={r.id} value={r.id}>{r.name}</option>
                                            for r in other_recipes
                                        ]}
                                </select>
                            </label>
                            <label className="field qty-field">
                                <span>Quantity ({unit_label})</span>
                                <input
                                    inputMode="decimal"
                                    value={qty}
                                    placeholder="e.g. 200"
                                    onInput={lambda (e: any) { qty = e.target.value; }}
                                />
                            </label>
                            <button type="submit" className="btn primary" disabled={busy}>
                                {"Adding…" if busy else "Add"}
                            </button>
                        </div>
                        {<p className="muted small">Your larder is empty. <Link
                                to="/larder"
                            >Add ingredients</Link> first.</p>
                            if kind == "ingredient" and len(larder) == 0
                            else None}
                        {<p className="muted small">You have no other recipes yet.</p>
                            if kind == "recipe" and len(other_recipes) == 0
                            else None}
                    </form>
                </div>
                <div className="card">
                    <h2>Steps</h2>
                    {<p className="muted">No steps yet. Use "Edit details" to add them.</p>
                        if len(d.steps) == 0
                        else <ol className="steps">
                            {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(d.steps)]}
                        </ol>}
                </div>
            </div>
            <div>
                <div className="card">
                    <h2>Allergens</h2>
                    {<p className="muted">None of the six tracked allergens, however deep.</p>
                        if len(d.allergens) == 0
                        else <div>
                            {[
                                <div key={a.allergen} className="allergen-row">
                                    <span className={"chip allergen-" + a.allergen}>
                                        {a.allergen}
                                    </span>
                                    <ul className="via">
                                        {[
                                            <li key={" > ".join(s.chain)}>
                                                {<span>via <Link
                                                        to={"/recipe/" + ([r.id for r in d.uses if r.kind == "recipe" and r.name == s.via] + [""])[0]}
                                                        className="strong"
                                                    >{s.via}</Link>: {" → ".join(
                                                        s.chain[1:]
                                                    )}</span>
                                                    if s.via != ""
                                                    else <span>directly: <span className="strong">
                                                            {s.chain[0]}
                                                        </span></span>}
                                            </li>
                                            for s in a.sources
                                        ]}
                                    </ul>
                                </div>
                                for a in d.allergens
                            ]}
                        </div>}
                </div>
                <div className="card">
                    <h2>✦ Substitutes</h2>
                    {<p
                        className="muted"
                    >Nothing to replace: this recipe has no tracked allergens.</p>
                        if len(d.allergens) == 0
                        else <div className="stack">
                            <p
                                className="muted small"
                            >Pick an allergen and the AI suggests swaps for the ingredients that bring it in.</p>
                            <div className="row">
                                <label className="field grow">
                                    <span>Allergen to avoid</span>
                                    <select
                                        value={swap_for if swap_for != "" else d.allergens[0].allergen}
                                        disabled={swap_busy}
                                        onChange={lambda (e: any) {
                                            swap_for = e.target.value;
                                            swaps = None;
                                            swap_error = "";
                                        }}
                                    >
                                        {[
                                            <option key={a.allergen} value={a.allergen}>
                                                {a.allergen}
                                            </option>
                                            for a in d.allergens
                                        ]}
                                    </select>
                                </label>
                                <button
                                    type="button"
                                    className="btn primary"
                                    disabled={swap_busy}
                                    onClick={ask_swaps}
                                >{"Asking…" if swap_busy else "Suggest substitutes"}</button>
                            </div>
                            {<Spinner label="The AI is thinking of substitutes…" />
                                if swap_busy
                                else None}
                            {<ErrorNote message={swap_error} onRetry={ask_swaps} />
                                if swap_error != "" and not swap_busy
                                else None}
                            {<div>
                                {[
                                    <div key={str(n)} className="suggestion">
                                        <div className="swap">
                                            {x.replaces}
                                            {<span className="muted small"> (in {x.inside})</span>
                                                if x.inside != ""
                                                else None}
                                            <span className="arrow">→</span>
                                            {x.suggestion}
                                        </div>
                                        {<div className="small muted">{x.amount}</div>
                                            if x.amount != ""
                                            else None}
                                        <div className="small">{x.reason}</div>
                                    </div>
                                    for (n, x) in enumerate(swaps.ideas)
                                ]}
                            </div>
                                if swaps is not None and not swap_busy
                                else None}
                        </div>}
                </div>
                <div className="card">
                    <h2>Used in</h2>
                    {<p className="muted">No recipe uses this one.</p>
                        if len(d.used_in) == 0
                        else <ul className="list">
                            {[
                                <li key={r.id}><Link to={"/recipe/" + r.id} className="strong">
                                        {r.name}
                                    </Link> <span className="muted small">
                                        {"directly" if r.direct else "through another recipe"}
                                    </span></li>
                                for r in d.used_in
                            ]}
                        </ul>}
                </div>
            </div>
        </div>
    </section>;
}
