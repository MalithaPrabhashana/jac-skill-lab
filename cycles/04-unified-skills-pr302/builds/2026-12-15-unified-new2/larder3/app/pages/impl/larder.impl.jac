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
    has notice: str = "";
    has filter_text: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = "Couldn't load your larder: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset_form {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        form_error = "";
    }

    def start_edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = list(it.allergens);
        form_error = "";
        notice = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        if a in picked {
            picked = [p for p in picked if p != a];
        } else {
            picked = picked + [a];
        }
    }

    async def save(e: any) {
        e.preventDefault();
        form_error = "";
        notice = "";
        value = 0.0;
        try {
            value = float(price.strip());
        } except Exception {
            form_error = "Enter the price per unit as a number, such as 0.004.";
            return;
        }
        saving = True;
        try {
            res: Outcome = Outcome(ok=False);
            if editing == "" {
                res = await add_ingredient(name, unit, value, picked);
            } else {
                res = await update_ingredient(editing, name, unit, value, picked);
            }
            if res.ok {
                notice = ("Added " if editing == "" else "Saved ") + name.strip() + ".";
                reset_form();
                await load();
            } else {
                form_error = res.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't save: " + str(err.detail);
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm("Remove " + it.name + " from your larder?") {
            return;
        }
        notice = "";
        try {
            res: Outcome = await delete_ingredient(it.id);
            if res.ok {
                notice = "Removed " + it.name + ".";
                await load();
            } else {
                load_error = res.error;
            }
        } except RemoteError as err {
            load_error = "Couldn't remove it: " + str(err.detail);
        }
    }

    shown = [it for it in items if filter_text.strip().lower() in it.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients your recipes use, with what they cost and the allergens they contain.</p>
            </div>
        </div>
        <div className="grid-2">
            <form className="card stack" onSubmit={save}>
                <h2>{"Add an ingredient" if editing == "" else "Change ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        name="name"
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <div className="row">
                    <label className="field">
                        <span>Unit</span>
                        <select
                            name="unit"
                            value={unit}
                            onChange={lambda (e: any) { unit = e.target.value; }}
                        >
                            <option value="g">g (grams)</option>
                            <option value="ml">ml (millilitres)</option>
                            <option value="piece">piece</option>
                        </select>
                    </label>
                    <label className="field">
                        <span>Price per {unit}</span>
                        <input
                            name="price"
                            inputMode="decimal"
                            value={price}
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
                            for a in ALLERGEN_LIST
                        ]}
                    </div>
                </fieldset>
                {<div className="alert alert-error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <div className="row-actions">
                    <button className="btn btn-primary" type="submit" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Add ingredient" if editing == "" else "Save changes")}
                    </button>
                    {<button
                        className="btn btn-ghost"
                        type="button"
                        onClick={lambda { reset_form(); }}
                    >Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <div className="card">
                <div className="card-head">
                    <h2>Your ingredients <span className="count">{len(items)}</span></h2>
                    <input
                        className="search"
                        placeholder="Filter…"
                        value={filter_text}
                        onInput={lambda (e: any) { filter_text = e.target.value; }}
                    />
                </div>
                {<div className="alert alert-ok">{notice}</div> if notice != "" else None}
                {<ErrorBox message={load_error} retry={load} /> if load_error != "" else None}
                {<Spinner />
                    if loading and len(items) == 0
                    else (
                        <Empty title="Your larder is empty.">
                            <p
                                className="muted"
                            >Add the ingredients you cook with, or import a recipe and let AI add them.</p>
                        </Empty>
                            if len(items) == 0 and load_error == ""
                            else (<div className="table-wrap">
                                <table className="table">
                                    <thead>
                                        <tr>
                                            <th>Name</th>
                                            <th>Price</th>
                                            <th>Allergens</th>
                                            <th>Used by</th>
                                            <th />
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {[
                                            <tr key={it.id}>
                                                <td className="strong">{it.name}</td>
                                                <td className="nowrap">
                                                    {unit_price(it.price, it.unit)}
                                                </td>
                                                <td><Chips items={it.allergens} /></td>
                                                <td className="small muted">
                                                    {", ".join(it.used_by)
                                                        if len(it.used_by) > 0
                                                        else "—"}
                                                </td>
                                                <td className="nowrap actions">
                                                    <button
                                                        className="btn btn-sm btn-ghost"
                                                        onClick={lambda { start_edit(it); }}
                                                    >Edit</button>
                                                    <button
                                                        className="btn btn-sm btn-danger-ghost"
                                                        onClick={lambda { drop(it) }}
                                                    >Remove</button>
                                                </td>
                                            </tr>
                                            for it in shown
                                        ]}
                                    </tbody>
                                </table>
                            </div>)
                    )}
            </div>
        </div>
    </section>;
}
