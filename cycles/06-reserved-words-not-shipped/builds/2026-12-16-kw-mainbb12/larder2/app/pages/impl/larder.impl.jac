impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has saving: bool = False;
    has form_error: str = "";
    has search: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            error = "Couldn't load your larder: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        allergens = [];
        form_error = "";
    }

    def start_edit(i: IngredientView) {
        editing = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        allergens = i.allergens;
        form_error = "";
        window.scrollTo(0, 0);
    }

    async def save(e: any) {
        e.preventDefault();
        cost = float(price) if price.strip() != "" else -1.0;
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if cost < 0 or cost != cost {
            form_error = "Enter a price per unit of 0 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            if editing != "" {
                await update_ingredient(editing, name, unit, cost, allergens);
            } else {
                await add_ingredient(name, unit, cost, allergens);
            }
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def remove(i: IngredientView) {
        note = f" It is used by {i.used_by} recipe(s), which will lose it."
            if i.used_by > 0
            else "";
        if not window.confirm(f"Delete {i.name}?{note}") {
            return;
        }
        try {
            await delete_ingredient(i.id);
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            error = "Couldn't delete it: " + err.detail;
        }
    }

    words = search.strip().lower();
    shown = [i for i in items if words == "" or words in i.name.lower()];

    return <section>
        <div className="page-head">
            <div><h1>Larder</h1><p>The ingredients your recipes are made from.</p></div>
        </div>
        <div className="card">
            <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
            <form onSubmit={save} className="stack">
                <div className="form-grid">
                    <label className="field">
                        Name
                        <input
                            value={name}
                            placeholder="e.g. Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <label className="field">
                        Unit
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            <option value="g">g (grams)</option>
                            <option value="ml">ml (millilitres)</option>
                            <option value="piece">piece</option>
                        </select></label>
                    <label className="field">
                        {f"Price per {unit}"}
                        <input
                            type="number"
                            min="0"
                            step="any"
                            inputMode="decimal"
                            value={price}
                            placeholder="0.002"
                            onInput={lambda (e: any) { price = e.target.value; }}
                        />
                    </label>
                </div>
                <div>
                    <div className="muted small" style={{"marginBottom": "0.35rem"}}>Contains</div>
                    <AllergenPicker
                        chosen={allergens}
                        onChange={lambda (v: list[str]) { allergens = v; }}
                    />
                </div>
                {<div className="notice error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <div className="row">
                    <button type="submit" className="primary" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add ingredient")}
                    </button>
                    {<button type="button" onClick={reset}>Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
        </div>
        <div className="card">
            <div className="spread" style={{"marginBottom": "0.5rem"}}>
                <h2>{f"Ingredients ({len(items)})"}</h2>
                <input
                    type="search"
                    placeholder="Search"
                    aria-label="Search ingredients"
                    value={search}
                    onInput={lambda (e: any) { search = e.target.value; }}
                />
            </div>
            <ErrorNote message={error} onRetry={load} />
            {<Loading />
                if loading
                else (
                    <p className="empty">
                        {"Nothing in your larder yet. Add your first ingredient above."
                            if len(items) == 0
                            else "No ingredient matches."}
                    </p>
                        if len(shown) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Name</th>
                                        <th className="num">Price</th>
                                        <th>Allergens</th>
                                        <th className="num hide-sm">Used in</th>
                                        <th />
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={i.id}>
                                            <td><strong>{i.name}</strong></td>
                                            <td className="num">{unit_price(
                                                    i.price
                                                )} / {i.unit}</td>
                                            <td>
                                                <AllergenTags
                                                    allergens={i.allergens}
                                                    none_text="none"
                                                />
                                            </td>
                                            <td className="num hide-sm">{i.used_by}</td>
                                            <td className="num">
                                                <button
                                                    className="link"
                                                    onClick={lambda { start_edit(i); }}
                                                >Edit</button>
                                                <button
                                                    className="link danger"
                                                    onClick={lambda { remove(i) }}
                                                >Delete</button>
                                            </td>
                                        </tr>
                                        for i in shown
                                    ]}
                                </tbody>
                            </table>
                        </div>
                )}
        </div>
    </section>;
}
