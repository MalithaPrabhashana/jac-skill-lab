impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has saving: bool = False;
    has form_error: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            load_error = problem(e);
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
        picked = [];
        form_error = "";
    }

    def edit(i: IngredientView) {
        editing = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        picked = i.allergens;
        form_error = "";
        window.scrollTo({"top": 0, "behavior": "smooth"});
    }

    def toggle(a: str) {
        if a in picked {
            picked = [x for x in picked if x != a];
        } else {
            picked = picked + [a];
        }
    }

    async def save(e: any) {
        e.preventDefault();
        cost: float = parseFloat(price);
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if isNaN(cost) or cost < 0 {
            form_error = "Enter a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            if editing == "" {
                await add_ingredient(name, unit, cost, picked);
            } else {
                await update_ingredient(editing, name, unit, cost, picked);
            }
            reset();
            await load();
        } except RemoteError as err {
            form_error = problem(err);
        }
        saving = False;
    }

    async def drop(i: IngredientView) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        try {
            await delete_ingredient(i.id);
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            load_error = problem(err);
        }
    }

    shown = [i for i in items if query.strip().lower() in i.name.lower()];

    return <div className="stack-lg">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients your recipes are made of, each priced per unit.</p>
            </div>
        </div>
        <form className="card stack" onSubmit={save}>
            <h2>{("Edit " + name if editing != "" else "Add an ingredient")}</h2>
            <div className="grid-3">
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Unit</span>
                    <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                        {[<option key={u} value={u}>{u}</option> for u in UNIT_NAMES]}
                    </select>
                </label>
                <label className="field">
                    <span>Price per {unit} ($)</span>
                    <input
                        value={price}
                        inputMode="decimal"
                        placeholder="0.002"
                        onInput={lambda (e: any) { price = e.target.value; }}
                    />
                </label>
            </div>
            <fieldset className="field">
                <legend>Allergens it contains</legend>
                <div className="checks">
                    {[
                        <label key={a} className={"check" + (" on" if a in picked else "")}>
                            <input
                                type="checkbox"
                                checked={a in picked}
                                onChange={lambda { toggle(a); }}
                            />
                            {a}
                        </label>
                        for a in ALLERGEN_NAMES
                    ]}
                </div>
            </fieldset>
            {<div className="alert" role="alert">{form_error}</div> if form_error != "" else None}
            <div className="row">
                <button className="btn primary" type="submit" disabled={saving}>
                    {(
                        "Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add to larder")
                    )}
                </button>
                {<button className="btn ghost" type="button" onClick={reset}>Cancel</button>
                    if editing != ""
                    else None}
            </div>
        </form>
        <section className="card stack">
            <div className="row spread">
                <h2>{len(items)} ingredient{("" if len(items) == 1 else "s")}</h2>
                <input
                    className="search"
                    placeholder="Search…"
                    value={query}
                    onInput={lambda (e: any) { query = e.target.value; }}
                />
            </div>
            <ErrorBox message={load_error} onRetry={load} />
            {<Spinner />
                if loading and len(items) == 0
                else (
                    <p className="empty">Nothing here yet. Add your first ingredient above.</p>
                        if len(items) == 0 and load_error == ""
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr>
                                        <th>Name</th>
                                        <th>Unit</th>
                                        <th>Price / unit</th>
                                        <th>Allergens</th>
                                        <th>Used in</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={i.id}>
                                            <td className="strong">{i.name}</td>
                                            <td>{i.unit}</td>
                                            <td>{unit_price(i.price)}</td>
                                            <td><Chips names={i.allergens} empty="none" /></td>
                                            <td className="muted">
                                                {(
                                                    ", ".join(i.used_in)
                                                        if len(i.used_in) > 0
                                                        else "—"
                                                )}
                                            </td>
                                            <td className="actions">
                                                <button
                                                    className="btn small ghost"
                                                    onClick={lambda { edit(i); }}
                                                >Edit</button>
                                                <button
                                                    className="btn small danger"
                                                    onClick={lambda { drop(i) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for i in shown
                                    ]}
                                </tbody>
                            </table>
                        </div>
                )}
        </section>
    </div>;
}
