impl page -> JsxPage {
    has text: str = "";
    has reading: bool = False;
    has failure: str = "";
    has name: str = "";
    has servings: str = "4";
    has steps: str = "";
    has items: list[DraftItem] = [];
    has keys: list[int] = [];
    has next_key: int = 0;
    has drafted: bool = False;
    has larder: list[IngredientInfo] = [];
    has recipes: list[RecipeInfo] = [];
    has saving: bool = False;
    has save_note: str = "";

    async def read_it {
        if text.strip() == "" {
            failure = "Paste a recipe first.";
            return;
        }
        reading = True;
        failure = "";
        save_note = "";
        try {
            res: DraftResult = await parse_recipe(text);
            if res.ok and res.draft is not None {
                d: Draft = res.draft;
                name = d.name;
                servings = str(d.servings);
                steps = "\n".join(d.steps);
                items = d.items;
                keys = list(range(len(d.items)));
                next_key = len(d.items);
                larder = await list_ingredients();
                recipes = await list_recipes();
                drafted = True;
            } else {
                failure = res.error;
            }
        } except RemoteError as err {
            failure = "Couldn't reach the server: " + str(err.detail);
        }
        reading = False;
    }

    async def submit_text(e: any) {
        e.preventDefault();
        await read_it();
    }

    def put(n: int, it: DraftItem) {
        items = [it if k == n else x for (k, x) in enumerate(items)];
    }

    def drop(n: int) {
        items = [x for (k, x) in enumerate(items) if k != n];
        keys = [x for (k, x) in enumerate(keys) if k != n];
    }

    def rename(n: int, it: DraftItem, value: str) {
        put(
            n,
            DraftItem(
                name=value,
                qty=it.qty,
                unit=it.unit,
                said=it.said,
                match_kind=it.match_kind,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def requantify(n: int, it: DraftItem, value: str) {
        q = it.qty;
        try {
            q = float(value);
        } except ValueError {
            q = 0.0;
        }
        put(
            n,
            DraftItem(
                name=it.name,
                qty=q,
                unit=it.unit,
                said=it.said,
                match_kind=it.match_kind,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def rematch(n: int, it: DraftItem, value: str) {
        if value.startswith("ing:") {
            found = [i for i in larder if i.id == value[4:]];
            if len(found) > 0 {
                g = found[0];
                put(
                    n,
                    DraftItem(
                        name=g.name,
                        qty=it.qty,
                        unit=g.unit,
                        said=it.said,
                        match_kind="ingredient",
                        match_id=g.id,
                        price=g.price,
                        allergens=g.allergens,
                    ),
                );
            }
        } elif value.startswith("rec:") {
            found_r = [r for r in recipes if r.id == value[4:]];
            if len(found_r) > 0 {
                r = found_r[0];
                put(
                    n,
                    DraftItem(
                        name=r.name,
                        qty=it.qty,
                        unit="servings",
                        said=it.said,
                        match_kind="recipe",
                        match_id=r.id,
                        price=0.0,
                        allergens=r.allergens,
                    ),
                );
            }
        } else {
            put(
                n,
                DraftItem(
                    name=it.name,
                    qty=it.qty,
                    unit=it.unit if it.unit in UNITS else "g",
                    said=it.said,
                    match_kind="new",
                    match_id="",
                    price=it.price,
                    allergens=it.allergens,
                ),
            );
        }
    }

    def reunit(n: int, it: DraftItem, value: str) {
        put(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=value,
                said=it.said,
                match_kind=it.match_kind,
                match_id=it.match_id,
                price=it.price,
                allergens=it.allergens,
            ),
        );
    }

    def reprice(n: int, it: DraftItem, value: str) {
        p = it.price;
        try {
            p = float(value);
        } except ValueError {
            p = 0.0;
        }
        put(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                said=it.said,
                match_kind=it.match_kind,
                match_id=it.match_id,
                price=p,
                allergens=it.allergens,
            ),
        );
    }

    def flip_allergen(n: int, it: DraftItem, a: str) {
        now = [x for x in it.allergens if x != a] if a in it.allergens else it.allergens + [a];
        put(
            n,
            DraftItem(
                name=it.name,
                qty=it.qty,
                unit=it.unit,
                said=it.said,
                match_kind=it.match_kind,
                match_id=it.match_id,
                price=it.price,
                allergens=now,
            ),
        );
    }

    def add_row {
        keys = keys + [next_key];
        next_key = next_key + 1;
        items = items + [
            DraftItem(
                name="",
                qty=1.0,
                unit="g",
                said="",
                match_kind="new",
                match_id="",
                price=0.0,
                allergens=[],
            ),
        ];
    }

    async def save(e: any) {
        e.preventDefault();
        count = 0;
        try {
            count = int(servings.strip());
        } except ValueError {
            save_note = "Servings must be a whole number.";
            return;
        }
        saving = True;
        save_note = "";
        try {
            res: Outcome = await save_draft(
                Draft(name=name, servings=count, steps=steps.split("\n"), items=items)
            );
            if res.ok {
                navigate("/recipe/" + res.id);
            } else {
                save_note = res.message;
            }
        } except RemoteError as err {
            save_note = "Couldn't save it: " + str(err.detail);
        }
        saving = False;
    }

    def start_over {
        drafted = False;
        items = [];
        failure = "";
        save_note = "";
    }

    news = len([x for x in items if x.match_kind == "new"]);

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Import a recipe</h1>
                <p
                    className="muted"
                >Paste a recipe from anywhere. The AI reads its ingredients, quantities and steps, matches what's already in your larder, and you check it before it's saved.</p>
            </div>
        </div>
        {<form className="card stack" onSubmit={submit_text} aria-label="Paste a recipe">
            <label className="field">
                <span>Recipe text</span>
                <textarea
                    rows={14}
                    value={text}
                    disabled={reading}
                    placeholder="Pancakes (serves 4)\n\n200g plain flour\n2 eggs\n300ml milk\n\nWhisk everything together, rest 10 minutes, and fry in a hot pan."
                    onInput={lambda (e: any) { text = e.target.value; }}
                ></textarea>
            </label>
            {<Spinner label="The AI is reading your recipe…" /> if reading else None}
            {<ErrorNote message={failure} onRetry={read_it if text.strip() != "" else None} />
                if failure != "" and not reading
                else None}
            <div className="row">
                <button type="submit" className="btn primary" disabled={reading}>
                    {"Reading…" if reading else "✦ Read with AI"}
                </button>
            </div>
        </form>
            if not drafted
            else <form className="stack" onSubmit={save} aria-label="Review the recipe">
                <div className="card stack">
                    <div className="card-head">
                        <h2>Review before saving</h2>
                        <button
                            type="button"
                            className="btn ghost"
                            onClick={start_over}
                        >← Paste another</button>
                    </div>
                    <div className="row">
                        <label className="field grow">
                            <span>Name</span>
                            <input
                                value={name}
                                onInput={lambda (e: any) { name = e.target.value; }}
                            />
                        </label>
                        <label className="field">
                            <span>Servings</span>
                            <input
                                inputMode="numeric"
                                value={servings}
                                onInput={lambda (e: any) { servings = e.target.value; }}
                            />
                        </label>
                    </div>
                    <label className="field">
                        <span>Steps <em className="muted">(one per line)</em></span>
                        <textarea
                            rows={6}
                            value={steps}
                            onInput={lambda (e: any) { steps = e.target.value; }}
                        ></textarea>
                    </label>
                </div>
                <div className="card">
                    <div className="card-head">
                        <h2>Ingredients <span className="count">{len(items)}</span></h2>
                        <span className="muted small">
                            {f"{news} new to your larder"
                                if news > 0
                                else "All found in your larder"}
                        </span>
                    </div>
                    {[
                        <div key={str(keys[n]) if n < len(keys) else str(n)} className="draft-row">
                            <label className="field">
                                <span>{"Uses" if it.match_kind != "new" else "New ingredient"} {<em
                                        className="muted"
                                    >"{it.said}"</em>
                                        if it.said != ""
                                        else None}</span>
                                <select
                                    aria-label="Match"
                                    value={("ing:" + it.match_id) if it.match_kind == "ingredient" else (("rec:" + it.match_id) if it.match_kind == "recipe" else "new")}
                                    onChange={lambda (e: any) { rematch(n, it, e.target.value); }}
                                >
                                    <option value="new">+ New ingredient</option>
                                    <optgroup label="Your larder">
                                        {[
                                            <option
                                                key={g.id}
                                                value={"ing:" + g.id}
                                            >{g.name} ({g.unit})</option>
                                            for g in larder
                                        ]}
                                    </optgroup>
                                    {<optgroup label="Your recipes">
                                        {[
                                            <option
                                                key={r.id}
                                                value={"rec:" + r.id}
                                            >{r.name} (servings)</option>
                                            for r in recipes
                                        ]}
                                    </optgroup>
                                        if len(recipes) > 0
                                        else None}
                                </select>
                            </label>
                            <label className="field">
                                <span>Quantity</span>
                                <input
                                    inputMode="decimal"
                                    defaultValue={amount(it.qty)}
                                    onInput={lambda (e: any) { requantify(n, it, e.target.value); }}
                                />
                            </label>
                            <div className="field">
                                <span>Unit</span>
                                {<select
                                    value={it.unit}
                                    onChange={lambda (e: any) { reunit(n, it, e.target.value); }}
                                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                                    if it.match_kind == "new"
                                    else <span className="unit-fixed">{it.unit} <span
                                            className={"badge " + ("match" if it.match_kind != "new" else "new")}
                                        >
                                            {"recipe" if it.match_kind == "recipe" else "in larder"}
                                        </span></span>}
                            </div>
                            <div className="field">
                                <span>&nbsp;</span>
                                <button
                                    type="button"
                                    className="x"
                                    aria-label={"Remove " + it.name}
                                    title="Remove"
                                    onClick={lambda { drop(n); }}
                                >✕</button>
                            </div>
                            {<div className="draft-new">
                                <input
                                    className="grow"
                                    aria-label="New ingredient name"
                                    value={it.name}
                                    placeholder="Name"
                                    onInput={lambda (e: any) { rename(n, it, e.target.value); }}
                                />
                                <label className="row center small">$ <input
                                        className="qty-input"
                                        inputMode="decimal"
                                        aria-label="Price per unit"
                                        defaultValue={str(it.price)}
                                        onInput={lambda (e: any) { reprice(n, it, e.target.value); }}
                                    /> / {it.unit}</label>
                                <span className="checks">
                                    {[
                                        <label
                                            key={a}
                                            className={"check" + (" on" if a in it.allergens else "")}
                                        >
                                            <input
                                                type="checkbox"
                                                checked={a in it.allergens}
                                                onChange={lambda { flip_allergen(n, it, a); }}
                                            />
                                            <span>{a}</span>
                                        </label>
                                        for a in ALLERGENS
                                    ]}
                                </span>
                            </div>
                                if it.match_kind == "new"
                                else None}
                        </div>
                        for (n, it) in enumerate(items)
                    ]}
                    <button
                        type="button"
                        className="btn ghost"
                        onClick={add_row}
                    >+ Add an ingredient</button>
                </div>
                <Notice message={save_note} ok={False} />
                <div className="row">
                    <button type="submit" className="btn primary" disabled={saving}>
                        {"Saving…" if saving else "Save recipe"}
                    </button>
                    <Link to="/recipes" className="btn ghost">Cancel</Link>
                </div>
            </form>}
    </section>;
}
