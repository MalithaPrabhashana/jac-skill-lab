impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has read_error: str = "";
    has draft: Draft | None = None;
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has save_error: str = "";
    has saving: bool = False;

    async def read(e: any) {
        if e is not None {
            e.preventDefault();
        }
        read_error = "";
        if text.strip() == "" {
            read_error = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            reply: DraftReply = await draft_recipe(text);
            if reply.error != "" or reply.draft is None {
                read_error = reply.error or "The AI couldn't read that recipe.";
            } else {
                d: Draft = reply.draft;
                draft = d;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                save_error = "";
            }
        } except RemoteError as err {
            read_error = "Couldn't reach the AI: " + err.detail;
        }
        reading = False;
    }

    def change(n: int, field: str, value: any) {
        updated: list[DraftItem] = [];
        for (k, it) in enumerate(items) {
            if k == n {
                updated.append(
                    DraftItem(
                        name=value if field == "name" else it.name,
                        quantity=value if field == "quantity" else it.quantity,
                        unit=value if field == "unit" else it.unit,
                        ingredient_id="" if field == "name" else it.ingredient_id,
                        price=value if field == "price" else it.price,
                        allergens=value if field == "allergens" else it.allergens,
                    ),
                );
            } else {
                updated.append(it);
            }
        }
        items = updated;
    }

    def flip(n: int, a: str) {
        now = items[n].allergens;
        change(n, "allergens", [x for x in now if x != a] if a in now else now + [a]);
    }

    def drop(n: int) {
        items = [it for (k, it) in enumerate(items) if k != n];
    }

    def number(raw: str) -> float {
        v = float(raw) if raw.strip() != "" else 0.0;
        return 0.0 if v != v else v;
    }

    async def save {
        save_error = "";
        count = int(servings) if servings.strip().isdigit() else 0;
        if name.strip() == "" {
            save_error = "Give the recipe a name.";
            return;
        }
        if count < 1 {
            save_error = "Servings must be a whole number of 1 or more.";
            return;
        }
        for it in items {
            if it.quantity <= 0 {
                save_error = f"{it.name or 'An ingredient'} needs a quantity of more than 0.";
                return;
            }
        }
        saving = True;
        try {
            made = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            saving = False;
            navigate("/recipe/" + made);
            return;
        } except RemoteError as err {
            save_error = err.detail;
        }
        saving = False;
    }

    def start_over {
        draft = None;
        items = [];
        save_error = "";
    }

    known = len([it for it in items if it.ingredient_id != ""]);
    fresh = len(items) - known;

    return <>
        <div className="page-head">
            <div>
                <p className="small"><Link to="/recipes">← Recipes</Link></p>
                <h1>Import a recipe with AI</h1>
                <p
                >Paste a recipe as plain text. The AI turns it into ingredients, quantities and steps, and you check it before it's saved.</p>
            </div>
        </div>
        {<section className="card" aria-labelledby="paste-head">
            <h2 id="paste-head">Paste your recipe</h2>
            <form onSubmit={read}>
                <div className="field">
                    <label htmlFor="paste" className="sr-only">Recipe text</label>
                    <textarea
                        id="paste"
                        rows={12}
                        value={text}
                        disabled={reading}
                        placeholder="Grandma's pancakes (makes 8)\n\n1 1/2 cups flour\n1 cup milk\n2 eggs\n…\n\nWhisk everything, then fry ladlefuls until golden."
                        onInput={lambda (e: any) { text = e.target.value; }}
                    ></textarea>
                </div>
                {<Loading text="The AI is reading your recipe… this can take a few seconds." />
                    if reading
                    else None}
                {<div className="notice error" role="alert">
                    <span>{read_error}</span>
                    {<button
                        className="btn small"
                        type="button"
                        onClick={lambda { read(None) }}
                    >Try again</button>
                        if text.strip() != ""
                        else None}
                </div>
                    if read_error != ""
                    else None}
                <button className="btn primary" type="submit" disabled={reading}>
                    {"Reading…" if reading else "✨ Read with AI"}
                </button>
            </form>
        </section>
            if draft is None
            else None}
        {<>
            <section className="card" aria-labelledby="review-head">
                <div className="page-head" style={{"marginBottom": "0.5rem"}}>
                    <h2 id="review-head" style={{"margin": "0"}}>Review the draft</h2>
                    <span
                        className="muted small"
                    >{known} from your larder · {fresh} new to add</span>
                </div>
                <p
                    className="muted small"
                >Nothing is saved until you press Save. Fix anything the AI got wrong.</p>
                <div className="row">
                    <div className="field" style={{"flex": "3"}}>
                        <label htmlFor="dr-name">Name</label>
                        <input
                            id="dr-name"
                            value={name}
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </div>
                    <div className="field">
                        <label htmlFor="dr-serves">Servings</label>
                        <input
                            id="dr-serves"
                            type="number"
                            min="1"
                            step="1"
                            value={servings}
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </div>
                </div>
                <h3>Ingredients</h3>
                {<p className="muted">The AI found no ingredients. You can still save the steps.</p>
                    if len(items) == 0
                    else None}
                <div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th>Quantity</th>
                                <th>Unit</th>
                                <th>Price / unit</th>
                                <th>Allergens</th>
                                <th><span className="sr-only">Remove</span></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={str(n)}>
                                    <td style={{"minWidth": "150px"}}>
                                        <input
                                            aria-label="Ingredient name"
                                            value={it.name}
                                            onInput={lambda (e: any) { change(n, "name", e.target.value); }}
                                        />
                                        <div className="small" style={{"marginTop": "0.2rem"}}>
                                            {<span className="tag plain">in your larder</span>
                                                if it.ingredient_id != ""
                                                else <span className="tag">new</span>}
                                        </div>
                                    </td>
                                    <td style={{"minWidth": "90px"}}>
                                        <input
                                            aria-label={"Quantity of " + it.name}
                                            type="number"
                                            min="0"
                                            step="any"
                                            value={str(it.quantity)}
                                            onInput={lambda (e: any) { change(n, "quantity", number(e.target.value)); }}
                                        />
                                    </td>
                                    <td style={{"minWidth": "84px"}}>
                                        {<span>{it.unit}</span>
                                            if it.ingredient_id != ""
                                            else <select
                                                aria-label={"Unit of " + it.name}
                                                value={it.unit}
                                                onChange={lambda (e: any) { change(n, "unit", e.target.value); }}
                                            >
                                                {[
                                                    <option key={u} value={u}>{u}</option>
                                                    for u in UNITS
                                                ]}
                                            </select>}
                                    </td>
                                    <td style={{"minWidth": "100px"}}>
                                        {<span>{money(it.price)}</span>
                                            if it.ingredient_id != ""
                                            else <input
                                                aria-label={"Price per unit of " + it.name}
                                                type="number"
                                                min="0"
                                                step="any"
                                                value={str(it.price)}
                                                onInput={lambda (e: any) { change(n, "price", number(e.target.value)); }}
                                            />}
                                    </td>
                                    <td>
                                        {<div className="chips">
                                            {[
                                                <span key={a} className="tag">{a}</span>
                                                for a in it.allergens
                                            ]}
                                            {<span className="muted small">none</span>
                                                if len(it.allergens) == 0
                                                else None}
                                        </div>
                                            if it.ingredient_id != ""
                                            else <div className="chips">
                                                {[
                                                    <label
                                                        key={a}
                                                        className={"chip on" if a in it.allergens else "chip"}
                                                    >
                                                        <input
                                                            type="checkbox"
                                                            checked={a in it.allergens}
                                                            onChange={lambda { flip(n, a); }}
                                                        />
                                                        {a}
                                                    </label>
                                                    for a in ALLERGENS
                                                ]}
                                            </div>}
                                    </td>
                                    <td>
                                        <button
                                            className="btn small danger"
                                            aria-label={"Remove " + it.name}
                                            onClick={lambda { drop(n); }}
                                        >✕</button>
                                    </td>
                                </tr>
                                for (n, it) in enumerate(items)
                            ]}
                        </tbody>
                    </table>
                </div>
                <div className="field" style={{"marginTop": "1rem"}}>
                    <label htmlFor="dr-steps">Steps, one per line</label>
                    <textarea
                        id="dr-steps"
                        rows={8}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    ></textarea>
                </div>
                <ErrorBox message={save_error} />
                <div className="row">
                    <button className="btn primary" onClick={save} disabled={saving}>
                        {"Saving…" if saving else "Save recipe"}
                    </button>
                    <button
                        className="btn"
                        onClick={start_over}
                        disabled={saving}
                    >Back to the text</button>
                </div>
            </section>
        </>
            if draft is not None
            else None}
    </>;
}
