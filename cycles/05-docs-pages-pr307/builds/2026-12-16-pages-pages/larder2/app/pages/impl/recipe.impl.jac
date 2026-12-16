impl trail_text(path: list[str]) -> str {
    if len(path) == 1 {
        return "directly: " + path[0];
    }
    return "through " + " → ".join(path);
}

impl page(id: str) -> JsxPage {
    has detail: RecipeDetail | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ingredients: list[IngredientInfo] = [];
    has recipes: list[RecipeSummary] = [];
    has pick: str = "";
    has qty: str = "";
    has use_problem: str = "";
    has editing: bool = False;
    has e_name: str = "";
    has e_servings: str = "";
    has e_steps: str = "";
    has edit_problem: str = "";
    has busy: bool = False;

    async def load {
        load_error = "";
        try {
            detail = await get_recipe(id);
            ingredients = await list_ingredients();
            recipes = await list_recipes();
        } except RemoteError as err {
            load_error = "Couldn't load this recipe: " + err.detail;
        }
        loading = False;
    }

    async can with [id] entry {
        loading = True;
        editing = False;
        pick = "";
        qty = "";
        use_problem = "";
        await load();
    }

    def unit_of(item: str) -> str {
        for i in ingredients {
            if i.id == item {
                return i.unit;
            }
        }
        return "servings" if item != "" else "";
    }

    async def add_use(e: any) {
        e.preventDefault();
        use_problem = "";
        amount = parseFloat(qty);
        if pick == "" {
            use_problem = "Pick an ingredient or a recipe.";
            return;
        }
        if isNaN(amount) or amount <= 0 {
            use_problem = "Enter a quantity above 0.";
            return;
        }
        busy = True;
        try {
            done: Saved = await set_use(id, pick, amount);
            if done.ok {
                pick = "";
                qty = "";
                await load();
            } else {
                use_problem = done.error;
            }
        } except RemoteError as err {
            use_problem = "Couldn't save: " + err.detail;
        }
        busy = False;
    }

    async def drop_use(item: str) {
        use_problem = "";
        try {
            await remove_use(id, item);
            await load();
        } except RemoteError as err {
            use_problem = "Couldn't remove: " + err.detail;
        }
    }

    def change_use(u: UseInfo) {
        pick = u.item_id;
        qty = str(u.qty);
        use_problem = "";
    }

    def start_edit {
        if detail is not None {
            e_name = detail.name;
            e_servings = str(detail.servings);
            e_steps = "\n".join(detail.steps);
            edit_problem = "";
            editing = True;
        }
    }

    async def save_edit(e: any) {
        e.preventDefault();
        edit_problem = "";
        count = parseInt(e_servings);
        if isNaN(count) {
            edit_problem = "Enter how many servings it makes.";
            return;
        }
        busy = True;
        try {
            done: Saved = await save_recipe(id, e_name, count, e_steps.split("\n"));
            if done.ok {
                editing = False;
                await load();
            } else {
                edit_problem = done.error;
            }
        } except RemoteError as err {
            edit_problem = "Couldn't save: " + err.detail;
        }
        busy = False;
    }

    async def remove_recipe {
        if detail is None or not window.confirm(f"Delete the recipe {detail.name}?") {
            return;
        }
        try {
            done: Saved = await delete_recipe(id);
            if done.ok {
                navigate("/");
            } else {
                edit_problem = done.error;
            }
        } except RemoteError as err {
            edit_problem = "Couldn't delete: " + err.detail;
        }
    }

    if loading {
        return <Loading text="Loading recipe…" />;
    }
    if load_error != "" {
        return <ErrorNote text={load_error} on_retry={load} />;
    }
    if detail is None {
        return <div className="card empty">
            <p>This recipe isn't in your collection.</p>
            <Link to="/">Back to your recipes</Link>
        </div>;
    }
    d: RecipeDetail = detail;
    others = [r for r in recipes if r.id != d.id];
    head = <div className="page-head">
        <div>
            <p className="small-text"><Link to="/">← Recipes</Link></p>
            <h1>{d.name}</h1>
            <p>Makes {d.servings} serving{"" if d.servings == 1 else "s"} · total {money(
                    d.total_cost
                )}</p>
        </div>
        <div style={{"textAlign": "right"}}>
            <div className="stat">{money(d.cost_per_serving)}</div>
            <div className="muted small-text">per serving</div>
        </div>
    </div>;
    edit_card = <section className="card" aria-labelledby="edit-recipe">
        <h2 id="edit-recipe">Edit recipe</h2>
        <form onSubmit={save_edit}>
            <div className="row">
                <div className="field" style={{"flex": "3 1 200px"}}>
                    <label htmlFor="e-name">Name</label>
                    <input
                        id="e-name"
                        value={e_name}
                        onInput={lambda (e: any) { e_name = e.target.value; }}
                    />
                </div>
                <div className="field">
                    <label htmlFor="e-serv">Servings</label>
                    <input
                        id="e-serv"
                        type="number"
                        min="1"
                        value={e_servings}
                        onInput={lambda (e: any) { e_servings = e.target.value; }}
                    />
                </div>
            </div>
            <div className="field">
                <label htmlFor="e-steps">Steps <span className="muted">(one per line)</span></label>
                <textarea
                    id="e-steps"
                    rows={6}
                    value={e_steps}
                    onInput={lambda (e: any) { e_steps = e.target.value; }}
                ></textarea>
            </div>
            {<div className="notice error" role="alert">{edit_problem}</div>
                if edit_problem != ""
                else None}
            <div className="row">
                <button type="submit" className="primary" disabled={busy}>Save</button>
                <button type="button" onClick={lambda { editing = False; }}>Cancel</button>
            </div>
        </form>
    </section>;
    uses_card = <section className="card" aria-labelledby="uses">
        <h2 id="uses">Uses</h2>
        {<p className="muted">Nothing yet. Add the ingredients and recipes this one uses.</p>
            if len(d.uses) == 0
            else None}
        {<div className="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Item</th>
                        <th className="num">Quantity</th>
                        <th className="num">Cost</th>
                        <th><span className="sr-only">Actions</span></th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={u.item_id}>
                            <td>
                                {<Link to={"/recipe/" + u.item_id}>{u.name}</Link>
                                    if u.kind == "recipe"
                                    else <span>{u.name}</span>}
                                {<span
                                    className="tag plain"
                                    style={{"marginLeft": "0.4rem"}}
                                >recipe</span>
                                    if u.kind == "recipe"
                                    else None}
                                <div>
                                    {[
                                        <span key={a} className="tag">{a}</span>
                                        for a in u.allergens
                                    ]}
                                </div>
                            </td>
                            <td className="num">{f"{u.qty:g}"} {u.unit}</td>
                            <td className="num">{money(u.cost)}</td>
                            <td className="num">
                                <button
                                    type="button"
                                    className="link"
                                    onClick={lambda { change_use(u); }}
                                >Change</button>
                                <button
                                    type="button"
                                    className="link danger"
                                    onClick={lambda { drop_use(u.item_id) }}
                                >Remove</button>
                            </td>
                        </tr>
                        for u in d.uses
                    ]}
                    <tr className="total-row">
                        <td>Total</td>
                        <td></td>
                        <td className="num">{money(d.total_cost)}</td>
                        <td></td>
                    </tr>
                </tbody>
            </table>
        </div>
            if len(d.uses) > 0
            else None}
        <form onSubmit={add_use} style={{"marginTop": "1rem"}}>
            <h3>Add or change a use</h3>
            <div className="row">
                <div className="field" style={{"flex": "3 1 200px"}}>
                    <label htmlFor="use-pick">Ingredient or recipe</label>
                    <select
                        id="use-pick"
                        value={pick}
                        onChange={lambda (e: any) { pick = e.target.value; }}
                    >
                        <option value="">Choose…</option>
                        <optgroup label="Ingredients">
                            {[
                                <option key={i.id} value={i.id}>{i.name} ({i.unit})</option>
                                for i in ingredients
                            ]}
                        </optgroup>
                        <optgroup label="Recipes">
                            {[<option key={r.id} value={r.id}>{r.name}</option> for r in others]}
                        </optgroup>
                    </select>
                </div>
                <div className="field">
                    <label htmlFor="use-qty">Quantity{(" (" + unit_of(pick) + ")")
                            if pick != ""
                            else ""}</label>
                    <input
                        id="use-qty"
                        inputMode="decimal"
                        value={qty}
                        onInput={lambda (e: any) { qty = e.target.value; }}
                    />
                </div>
                <div className="field" style={{"flex": "0 0 auto"}}>
                    <button type="submit" className="primary" disabled={busy}>Save use</button>
                </div>
            </div>
            {<div className="notice error" role="alert">{use_problem}</div>
                if use_problem != ""
                else None}
            {<p className="muted small-text">Your larder is empty: <Link
                    to="/larder"
                >add ingredients</Link> first.</p>
                if len(ingredients) == 0
                else None}
        </form>
    </section>;
    steps_card = <section className="card" aria-labelledby="steps">
        <div className="row" style={{"justifyContent": "space-between"}}>
            <h2 id="steps">Steps</h2>
            <div className="row">
                <button
                    type="button"
                    className="small"
                    onClick={lambda { start_edit(); }}
                >Edit recipe</button>
                <button
                    type="button"
                    className="small danger"
                    onClick={remove_recipe}
                >Delete</button>
            </div>
        </div>
        {<ol className="steps">{[<li key={n}>{s}</li> for (n, s) in enumerate(d.steps)]}</ol>
            if len(d.steps) > 0
            else <p className="muted">No steps written yet.</p>}
        {<div className="notice error" role="alert">{edit_problem}</div>
            if edit_problem != "" and not editing
            else None}
    </section>;
    allergen_card = <section className="card" aria-labelledby="allergens">
        <h2 id="allergens">Allergens</h2>
        {<p className="muted">None of the listed allergens, however deep it goes.</p>
            if len(d.allergens) == 0
            else None}
        {[
            <div key={a.allergen} style={{"marginBottom": "0.6rem"}}>
                <span className="tag">{a.allergen}</span>
                <ul
                    className="small-text"
                    style={{"margin": "0.2rem 0 0", "paddingLeft": "1.2rem"}}
                >{[<li key={" > ".join(t)}>{trail_text(t)}</li> for t in a.trails]}</ul>
            </div>
            for a in d.allergens
        ]}
    </section>;
    used_card = <section className="card" aria-labelledby="used-in">
        <h2 id="used-in">Used in</h2>
        {<p className="muted">No other recipe uses this one.</p> if len(d.used_in) == 0 else None}
        <ul style={{"margin": 0, "paddingLeft": "1.2rem"}}>
            {[
                <li key={u.id}><Link to={"/recipe/" + u.id}>{u.name}</Link> <span
                        className="muted small-text"
                    >{"directly" if u.direct else "through another recipe"}</span></li>
                for u in d.used_in
            ]}
        </ul>
    </section>;
    return <div>
        {head}
        <div className="two-col">
            <div>{edit_card if editing else None}{uses_card}{steps_card}</div>
            <div>
                {allergen_card}
                <SubstitutesPanel
                    key={d.id}
                    recipe_id={d.id}
                    allergens={[a.allergen for a in d.allergens]}
                />
                {used_card}
            </div>
        </div>
    </div>;
}
