impl remake(
    x: DraftItem, name: str, link: str, qty: str, unit: str, price: str, allergens: list[str]
) -> DraftItem {
    return DraftItem(
        name=name, link=link, qty=qty, unit=unit, price=price, allergens=allergens, note=x.note
    );
}

impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has readProblem: str = "";
    has draft: Draft | None = None;
    has name: str = "";
    has servings: str = "";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has ingredients: list[IngredientView] = [];
    has recipes: list[RecipeSummary] = [];
    has saving: bool = False;
    has saveProblem: str = "";

    async def read {
        readProblem = "";
        if text.strip() == "" {
            readProblem = "Paste a recipe first.";
            return;
        }
        reading = True;
        try {
            got: DraftResult = await import_recipe(text);
            if got.ok and got.draft is not None {
                d: Draft = got.draft;
                draft = d;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                ingredients = await list_ingredients();
                recipes = await list_recipes();
            } else {
                readProblem = got.error;
            }
        } except RemoteError as err {
            readProblem = f"Couldn't reach Larder's server: {err.detail}";
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read();
    }

    def set_item(n: int, it: DraftItem) {
        items = [it if k == n else x for (k, x) in enumerate(items)];
    }

    def relink(n: int, x: DraftItem, link: str) {
        if link.startswith("i:") {
            for i in ingredients {
                if "i:" + i.id == link {
                    set_item(n, remake(x, i.name, link, x.qty, i.unit, str(i.price), i.allergens));
                }
            }
        } elif link.startswith("r:") {
            for r in recipes {
                if "r:" + r.id == link {
                    set_item(n, remake(x, r.name, link, x.qty, "servings", "0", r.allergens));
                }
            }
        } else {
            set_item(
                n,
                remake(
                    x, x.name, "", x.qty, x.unit if x.unit in UNITS else "g", x.price, x.allergens
                ),
            );
        }
    }

    def toggle(n: int, x: DraftItem, a: str) {
        kept = [y for y in x.allergens if y != a] if a in x.allergens else x.allergens + [a];
        set_item(n, remake(x, x.name, x.link, x.qty, x.unit, x.price, kept));
    }

    def add_line {
        items = items + [
            DraftItem(
                name="", link="", qty="", unit="g", price="0", allergens=[], note="Added by you"
            ),
        ];
    }

    def drop_line(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
    }

    def start_over {
        draft = None;
        items = [];
        saveProblem = "";
    }

    async def save(e: any) {
        e.preventDefault();
        saveProblem = "";
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            saveProblem = "Servings must be a whole number.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if done.ok {
                navigate("/recipe/" + done.id);
            } else {
                saveProblem = done.error;
            }
        } except RemoteError as err {
            saveProblem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    if draft is None {
        return <section className="page">
            <div className="page-head">
                <h1>Import a recipe with AI</h1>
                <p
                    className="muted"
                >Paste a recipe as plain text. The AI turns it into ingredients, quantities and steps, matches what is already in your larder, and you check it before anything is saved.</p>
            </div>
            <form className="card stack" onSubmit={submit_text}>
                <label className="field">
                    <span>Recipe text</span>
                    <textarea
                        rows={14}
                        value={text}
                        disabled={reading}
                        placeholder="Banana bread (makes 8 slices)\n\n3 ripe bananas\n250 g plain flour\n2 eggs\n100 g butter\n...\n\nMash the bananas, mix in…"
                        onInput={lambda (e: any) { text = e.target.value; }}
                    />
                </label>
                {<Loading text="The AI is reading your recipe… this takes a few seconds." />
                    if reading
                    else None}
                <Problem message={readProblem} onRetry={read if text.strip() != "" else None} />
                <div className="actions">
                    <button className="btn primary" type="submit" disabled={reading}>
                        {"Reading…" if reading else "Read with AI"}
                    </button>
                </div>
            </form>
        </section>;
    }
    new_count = len([x for x in items if x.link == ""]);
    return <section className="page">
        <div className="page-head">
            <h1>Check the recipe before saving</h1>
            <p
                className="muted"
            >The AI read this from your text. Correct anything it got wrong. {new_count} new ingredient{""
                    if new_count == 1
                    else "s"} will be added to your larder.</p>
        </div>
        <form className="stack" onSubmit={save}>
            <div className="card stack">
                <div className="row2">
                    <label className="field">
                        <span>Name</span>
                        <input value={name} onInput={lambda (e: any) { name = e.target.value; }} />
                    </label>
                    <label className="field">
                        <span>Servings it makes</span>
                        <input
                            value={servings}
                            inputMode="numeric"
                            onInput={lambda (e: any) { servings = e.target.value; }}
                        />
                    </label>
                </div>
                <label className="field">
                    <span>Steps, one per line</span>
                    <textarea
                        rows={6}
                        value={steps}
                        onInput={lambda (e: any) { steps = e.target.value; }}
                    />
                </label>
            </div>
            <div className="card stack">
                <h2>What it uses</h2>
                <div className="draft-items">
                    {[
                        <div key={str(n)} className="draft-item">
                            <label className="field">
                                <span>Name <span
                                        className={"chip " + ("tag-new" if x.link == "" else "tag-match")}
                                    >
                                        {"new"
                                            if x.link == ""
                                            else (
                                                "your recipe"
                                                    if x.link.startswith("r:")
                                                    else "in larder"
                                            )}
                                    </span></span>
                                <input
                                    value={x.name}
                                    disabled={x.link != ""}
                                    onInput={lambda (e: any) { set_item(n, remake(x, e.target.value, x.link, x.qty, x.unit, x.price, x.allergens)); }}
                                />
                            </label>
                            <label className="field">
                                <span>Quantity ({x.unit})</span>
                                <input
                                    value={x.qty}
                                    inputMode="decimal"
                                    onInput={lambda (e: any) { set_item(n, remake(x, x.name, x.link, e.target.value, x.unit, x.price, x.allergens)); }}
                                />
                            </label>
                            <label className="field">
                                <span>Is it…</span>
                                <select
                                    value={x.link}
                                    onChange={lambda (e: any) { relink(n, x, e.target.value); }}
                                >
                                    <option value="">A new ingredient</option>
                                    <optgroup label="In your larder">
                                        {[
                                            <option
                                                key={i.id}
                                                value={"i:" + i.id}
                                            >{i.name} ({i.unit})</option>
                                            for i in ingredients
                                        ]}
                                    </optgroup>
                                    <optgroup label="Your recipes">
                                        {[
                                            <option
                                                key={r.id}
                                                value={"r:" + r.id}
                                            >{r.name} (servings)</option>
                                            for r in recipes
                                        ]}
                                    </optgroup>
                                </select>
                            </label>
                            <button
                                className="btn small danger"
                                type="button"
                                aria-label={"Remove line " + str(n + 1)}
                                onClick={lambda { drop_line(n); }}
                            >Remove</button>
                            {<div className="extra">
                                <label className="field">
                                    <span>Unit</span>
                                    <select
                                        value={x.unit}
                                        onChange={lambda (e: any) { set_item(n, remake(x, x.name, x.link, x.qty, e.target.value, x.price, x.allergens)); }}
                                    >
                                        {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                                    </select>
                                </label>
                                <label className="field">
                                    <span>Price per {x.unit} (AI estimate)</span>
                                    <input
                                        value={x.price}
                                        inputMode="decimal"
                                        onInput={lambda (e: any) { set_item(n, remake(x, x.name, x.link, x.qty, x.unit, e.target.value, x.allergens)); }}
                                    />
                                </label>
                                <div
                                    className="checks"
                                    role="group"
                                    aria-label={"Allergens in " + x.name}
                                >
                                    {[
                                        <label
                                            key={a}
                                            className={"check" + (" on" if a in x.allergens else "")}
                                        >
                                            <input
                                                type="checkbox"
                                                checked={a in x.allergens}
                                                onChange={lambda { toggle(n, x, a); }}
                                            />
                                            {a}
                                        </label>
                                        for a in ALLERGENS
                                    ]}
                                </div>
                            </div>
                                if x.link == ""
                                else <div className="extra">
                                    <span className="hint">{x.note}</span>
                                    <Chips items={x.allergens} />
                                </div>}
                        </div>
                        for (n, x) in enumerate(items)
                    ]}
                </div>
                <div className="actions">
                    <button className="btn" type="button" onClick={add_line}>Add a line</button>
                </div>
            </div>
            <Problem message={saveProblem} />
            <div className="actions">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…" if saving else "Save recipe"}
                </button>
                <button className="btn" type="button" onClick={start_over}>Back to the text</button>
                <Link to="/" className="btn ghost">Cancel</Link>
            </div>
        </form>
    </section>;
}
