impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has saving: bool = False;
    has form_problem: str = "";
    has query: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = err.detail;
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
        form_problem = "";
    }

    def edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        allergens = it.allergens;
        form_problem = "";
        window.scrollTo(0, 0);
    }

    async def save(e: any) {
        e.preventDefault();
        form_problem = "";
        cost = parseFloat(price);
        if isNaN(cost) or cost < 0 {
            form_problem = "Enter a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        try {
            if editing == "" {
                await create_ingredient(name, unit, cost, allergens);
            } else {
                await update_ingredient(editing, name, unit, cost, allergens);
            }
            reset();
            await load();
        } except RemoteError as err {
            form_problem = err.detail;
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        problem = "";
        try {
            await delete_ingredient(it.id);
            if editing == it.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    shown = [it for it in items if query.strip().lower() in it.name.lower()];

    return <section>
        <h1>Larder</h1>
        <form onSubmit={save} className="card stack">
            <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
            <div className="row wrap">
                <label className="grow">Name
                    <input
                        name="name"
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label>Unit
                    <select
                        name="unit"
                        value={unit}
                        onChange={lambda (e: any) { unit = e.target.value; }}
                    >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select></label>
                <label>
                    {"Price per " + unit}
                    <input
                        name="price"
                        inputMode="decimal"
                        value={price}
                        placeholder="0.002"
                        onInput={lambda (e: any) { price = e.target.value; }}
                    />
                </label>
            </div>
            <div>
                <span className="label">Allergens</span>
                <AllergenPicker
                    chosen={allergens}
                    onChange={lambda (picked: list[str]) { allergens = picked; }}
                />
            </div>
            <ErrorBox message={form_problem} />
            <div className="row">
                <button type="submit" className="primary" disabled={saving}>
                    {"Saving…"
                        if saving
                        else ("Save changes" if editing != "" else "Add to larder")}
                </button>
                {<button type="button" className="ghost" onClick={reset}>Cancel</button>
                    if editing != ""
                    else None}
            </div>
        </form>
        <div className="row between">
            <h2>{plural(len(items), "ingredient")}</h2>
            <input
                className="search"
                placeholder="Search"
                value={query}
                onInput={lambda (e: any) { query = e.target.value; }}
            />
        </div>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner /> if loading else None}
        {<p className="muted empty">Nothing in your larder yet. Add your first ingredient above.</p>
            if not loading and len(items) == 0 and problem == ""
            else None}
        <ul className="list">
            {[
                <li key={it.id} className="item">
                    <div className="grow">
                        <strong>{it.name}</strong>
                        <div className="muted small">
                            {unit_price(it.price)
                                + " per "
                                + it.unit
                                + (
                                    " · used in " + plural(it.uses, "recipe") if it.uses > 0 else ""
                                )}
                        </div>
                    </div>
                    <AllergenTags items={it.allergens} />
                    <div className="row">
                        <button className="ghost" onClick={lambda { edit(it); }}>Edit</button>
                        <button
                            className="ghost danger"
                            onClick={lambda { drop(it) }}
                        >Remove</button>
                    </div>
                </li>
                for it in shown
            ]}
        </ul>
    </section>;
}
