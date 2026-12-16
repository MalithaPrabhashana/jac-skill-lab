impl UseLine(u: UseRow, onSave: any, onRemove: any) -> JsxElement {
    has qty: str = amount(u.qty);
    has busy: bool = False;

    changed = qty != amount(u.qty);

    async def save {
        busy = True;
        await onSave(u, qty);
        busy = False;
    }

    return <tr>
        <td>
            {<Link to={"/recipe/" + u.target}><strong>{u.name}</strong></Link>
                if u.kind == "recipe"
                else <strong>{u.name}</strong>}
            <div className="muted">{"recipe" if u.kind == "recipe" else "ingredient"}</div>
        </td>
        <td style={{"minWidth": "160px"}}>
            <div
                className="row"
                style={{"flexWrap": "nowrap", "gap": "0.4rem", "alignItems": "center"}}
            >
                <input
                    type="number"
                    min="0"
                    step="any"
                    value={qty}
                    style={{"width": "90px", "flex": "0 0 90px"}}
                    aria-label={"Quantity of " + u.name}
                    onInput={lambda (e: any) { qty = e.target.value; }}
                />
                <span className="muted narrow">{u.unit}</span>
                {<button className="small narrow" disabled={busy} onClick={save}>Save</button>
                    if changed
                    else None}
            </div>
        </td>
        <td className="num">{money(u.line_cost)}</td>
        <td className="right">
            <button className="danger small" onClick={lambda { onRemove(u) }}>Remove</button>
        </td>
    </tr>;
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loaded: bool = False;
    has problem: str = "";
    has said: str = "";
    has editing: bool = False;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has stock: list[IngredientRow] = [];
    has others: list[RecipeRow] = [];
    has kind: str = "ingredient";
    has target: str = "";
    has qty: str = "";
    has busy: bool = False;

    async def load {
        try {
            got: RecipeDetail | None = await recipe(id);
            detail = got;
            have: list[IngredientRow] = await ingredients();
            stock = have;
            rest: list[RecipeRow] = await recipes();
            others = [r for r in rest if r.id != id];
            problem = "" if got is not None else "This recipe doesn't exist, or isn't yours.";
        } except RemoteError as err {
            problem = "Couldn't load the recipe: " + err.detail;
        }
        loaded = True;
    }

    async can with [id] entry {
        loaded = False;
        said = "";
        editing = False;
        await load();
    }

    def start_edit {
        if detail is not None {
            name = detail.name;
            servings = str(detail.servings);
            steps = "\n".join(detail.steps);
            editing = True;
        }
    }

    async def save_head(e: any) {
        e.preventDefault();
        count = int(servings) if servings.strip() != "" else 0;
        busy = True;
        try {
            out: Outcome = await save_recipe(id, name, count, steps.split("\n"));
            if out.ok {
                said = out.message;
                problem = "";
                editing = False;
                await load();
            } else {
                problem = out.message;
                said = "";
            }
        } except RemoteError as err {
            problem = "Couldn't save: " + err.detail;
        }
        busy = False;
    }

    async def settle(out: Outcome) {
        if out.ok {
            said = out.message;
            problem = "";
            await load();
        } else {
            problem = out.message;
            said = "";
        }
    }

    async def add(e: any) {
        e.preventDefault();
        if target == "" {
            problem = "Pick what the recipe uses.";
            return;
        }
        how_much = float(qty) if qty.strip() != "" else 0.0;
        busy = True;
        try {
            out: Outcome = await add_use(id, kind, target, how_much);
            await settle(out);
            if out.ok {
                target = "";
                qty = "";
            }
        } except RemoteError as err {
            problem = "Couldn't add it: " + err.detail;
        }
        busy = False;
    }

    async def change_qty(u: UseRow, text: str) {
        how_much = float(text) if text.strip() != "" else 0.0;
        try {
            out: Outcome = await update_use(id, u.id, how_much);
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't save the quantity: " + err.detail;
        }
    }

    async def drop_use(u: UseRow) {
        try {
            out: Outcome = await remove_use(id, u.id);
            await settle(out);
        } except RemoteError as err {
            problem = "Couldn't remove it: " + err.detail;
        }
    }

    async def drop_recipe {
        if detail is None or not window.confirm(f"Delete {detail.name}?") {
            return;
        }
        try {
            out: Outcome = await delete_recipe(id);
            if out.ok {
                navigate("/recipes");
            } else {
                problem = out.message;
            }
        } except RemoteError as err {
            problem = "Couldn't delete: " + err.detail;
        }
    }

    unit_of = [i.unit for i in stock if i.id == target];
    unit_label = "servings" if kind == "recipe" else (unit_of[0] if len(unit_of) > 0 else "");

    if not loaded {
        return <Loading text="Loading recipe…" />;
    }
    if detail is None {
        return <>
            <Notice text={problem} kind="error" />
            <Link to="/recipes">Back to recipes</Link>
        </>;
    }

    return <>
        <div className="page-head">
            <div>
                <p className="muted" style={{"margin": "0"}}><Link
                        to="/recipes"
                    >Recipes</Link> /</p>
                <h1>{detail.name}</h1>
                <p className="sub">
                    {f"Makes {detail.servings} serving" + ("" if detail.servings == 1 else "s")}
                </p>
            </div>
            <div className="row" style={{"flex": "0 0 auto"}}>
                <button className="ghost narrow" onClick={lambda { start_edit(); }}>Edit</button>
                <button className="danger narrow" onClick={drop_recipe}>Delete</button>
            </div>
        </div>
        <Notice text={problem} kind="error" />
        <Notice text={said} kind="ok" />
        {<form className="card stack" onSubmit={save_head}>
            <h2>Edit recipe</h2>
            <div className="row">
                <label className="field">Name
                    <input
                        value={name}
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field narrow">Servings
                    <input
                        type="number"
                        min="1"
                        step="1"
                        value={servings}
                        onInput={lambda (e: any) { servings = e.target.value; }}
                    /></label>
            </div>
            <label className="field">Steps, one per line
                <textarea
                    value={steps}
                    onInput={lambda (e: any) { steps = e.target.value; }}
                /></label>
            <div className="row">
                <div className="narrow"><button type="submit" disabled={busy}>Save</button></div>
                <div className="narrow">
                    <button
                        type="button"
                        className="ghost"
                        onClick={lambda { editing = False; }}
                    >Cancel</button>
                </div>
            </div>
        </form>
            if editing
            else None}
        <div className="grid grid-3">
            <div className="card">
                <h3>Cost per serving</h3>
                <div className="stat">{money(detail.cost_per_serving)}</div>
                <p className="muted">{f"{money(detail.batch_cost)} for the whole recipe"}</p>
            </div>
            <div className="card">
                <h3>Allergens</h3>
                <Chips
                    items={[a.allergen for a in detail.allergens]}
                    empty="None found, however deep."
                />
            </div>
            <div className="card">
                <h3>Used in</h3>
                {<p className="muted">No other recipe uses this one.</p>
                    if len(detail.used_in) == 0
                    else <ul style={{"margin": "0", "paddingLeft": "1.1rem"}}>
                        {[
                            <li key={u.id}>
                                <Link to={"/recipe/" + u.id}>{u.name}</Link>
                                <span className="muted">
                                    {" — directly"
                                        if u.depth == 1
                                        else " — through " + " → ".join(u.via)}
                                </span>
                            </li>
                            for u in detail.used_in
                        ]}
                    </ul>}
            </div>
        </div>
        <div className="card">
            <h2>What it uses</h2>
            {<p className="empty">Nothing yet. Add ingredients or other recipes below.</p>
                if len(detail.uses) == 0
                else <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Item</th>
                                <th>Quantity</th>
                                <th className="num">Cost</th>
                                <th />
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <UseLine
                                    key={u.id + amount(u.qty)}
                                    u={u}
                                    onSave={change_qty}
                                    onRemove={drop_use}
                                />
                                for u in detail.uses
                            ]}
                        </tbody>
                    </table>
                </div>}
            <form className="row" style={{"marginTop": "1rem"}} onSubmit={add}>
                <label className="field narrow">Add
                    <select
                        value={kind}
                        onChange={lambda (e: any) {
                            kind = e.target.value;
                            target = "";
                        }}
                    >
                        <option value="ingredient">Ingredient</option>
                        <option value="recipe">Recipe</option>
                    </select></label>
                <label className="field">
                    {"Ingredient" if kind == "ingredient" else "Recipe"}
                    <select value={target} onChange={lambda (e: any) { target = e.target.value; }}>
                        <option value="">Choose…</option>
                        {[
                            <option key={i.id} value={i.id}>{f"{i.name} ({i.unit})"}</option>
                            for i in stock
                        ]
                            if kind == "ingredient"
                            else [
                                <option key={r.id} value={r.id}>{r.name}</option>
                                for r in others
                            ]}
                    </select>
                </label>
                <label className="field narrow">
                    {"Quantity" + (f" ({unit_label})" if unit_label != "" else "")}
                    <input
                        type="number"
                        min="0"
                        step="any"
                        value={qty}
                        style={{"width": "130px"}}
                        onInput={lambda (e: any) { qty = e.target.value; }}
                    />
                </label>
                <div className="narrow"><button type="submit" disabled={busy}>Add</button></div>
            </form>
            {<p className="muted" style={{"marginTop": "0.5rem"}}>Your larder is empty. <Link
                    to="/ingredients"
                >Add ingredients</Link> first.</p>
                if kind == "ingredient" and len(stock) == 0
                else None}
        </div>
        <div className="card">
            <h2>Where the allergens come from</h2>
            {<p className="muted">This recipe contains none of the six allergens.</p>
                if len(detail.allergens) == 0
                else <div className="stack">
                    {[
                        <div key={a.allergen}>
                            <span className="chip">{a.allergen}</span>
                            <ul style={{"margin": "0.35rem 0 0", "paddingLeft": "1.1rem"}}>
                                {[
                                    <li key={s.kind + s.id}>
                                        {<span>from the recipe <Link to={"/recipe/" + s.id}>
                                                {s.name}
                                            </Link><span className="muted">
                                                {" (via " + ", ".join(s.ingredients) + ")"}
                                            </span></span>
                                            if s.kind == "recipe"
                                            else <span>from the ingredient <strong>
                                                    {s.name}
                                                </strong></span>}
                                    </li>
                                    for s in a.sources
                                ]}
                            </ul>
                        </div>
                        for a in detail.allergens
                    ]}
                </div>}
        </div>
        <Substitutes recipe_id={id} allergens={[a.allergen for a in detail.allergens]} />
        <div className="card">
            <h2>Steps</h2>
            {<p className="muted">No steps yet. Use Edit to write them.</p>
                if len(detail.steps) == 0
                else <ol className="steps">
                    {[<li key={str(n)}>{s}</li> for (n, s) in enumerate(detail.steps)]}
                </ol>}
        </div>
    </>;
}

impl Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement {
    has picked: str = "";
    has busy: bool = False;
    has advice: Advice | None = None;
    has problem: str = "";

    chosen = picked if picked in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if chosen == "" {
            return;
        }
        busy = True;
        problem = "";
        advice = None;
        try {
            got: Advice = await substitutes(recipe_id, chosen);
            if got.ok {
                advice = got;
            } else {
                problem = got.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach the server: " + err.detail;
        }
        busy = False;
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>Substitutes</h2>
            <p
                className="muted"
            >Nothing to substitute: this recipe has none of the six allergens.</p>
        </div>;
    }

    return <div className="card">
        <h2>Substitutes</h2>
        <p
            className="muted"
        >Pick an allergen and AI suggests swaps for the ingredients that bring it in, however deep.</p>
        <div className="row">
            <label className="field narrow">Allergen
                <select
                    value={chosen}
                    style={{"minWidth": "140px"}}
                    onChange={lambda (e: any) {
                        picked = e.target.value;
                        advice = None;
                        problem = "";
                    }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select></label>
            <div className="narrow">
                <button disabled={busy} onClick={ask}>
                    {"Asking AI…" if busy else "Suggest substitutes"}
                </button>
            </div>
        </div>
        {<Loading text={f"Finding substitutes for {chosen}…"} /> if busy else None}
        <Retry text={problem} onRetry={ask} busy={busy} />
        {<div style={{"marginTop": "1rem"}}>
            <p className="muted">
                {f"Ingredients that bring in {advice.allergen}: " + ", ".join(advice.culprits)}
            </p>
            {[
                <div key={str(n)} className="suggest">
                    <div><strong>{s.ingredient}</strong> → <strong>{s.substitute}</strong></div>
                    <div className="muted">{s.reason}</div>
                </div>
                for (n, s) in enumerate(advice.swaps)
            ]}
        </div>
            if advice is not None
            else None}
    </div>;
}
