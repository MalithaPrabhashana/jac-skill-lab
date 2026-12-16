impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has edit_id: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has form_error: str = "";
    has saving: bool = False;
    has notice: str = "";
    has search: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = f"Couldn't load your larder: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        edit_id = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        form_error = "";
    }

    def start_edit(i: IngredientInfo) {
        edit_id = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        picked = i.allergens;
        form_error = "";
        notice = "";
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
        form_error = "";
        notice = "";
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        cost = 0.0;
        try {
            cost = float(price.strip() or "0");
        } except Exception {
            form_error = "The price must be a number, such as 0.002.";
            return;
        }
        if cost < 0.0 {
            form_error = "The price can't be negative.";
            return;
        }
        saving = True;
        try {
            kept: IngredientInfo = await save_ingredient(edit_id, name.strip(), unit, cost, picked);
            notice = f"Saved {kept.name}.";
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def drop(i: IngredientInfo) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        notice = "";
        try {
            await delete_ingredient(i.id);
            if edit_id == i.id {
                reset();
            }
            notice = f"Removed {i.name}.";
            await load();
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    wanted = search.strip().lower();
    shown = [i for i in items if wanted == "" or wanted in i.name.lower()];
    per = {"g": "per gram", "ml": "per ml", "piece": "per piece"};

    return <div>
        <div className="page-head">
            <div>
                <h1>Your larder</h1>
                <p
                    className="sub"
                >The ingredients your recipes are made of: what each is measured in, costs and contains.</p>
            </div>
        </div>
        <div className="grid-side">
            <form className="card stack" onSubmit={save}>
                <h2>{"Edit ingredient" if edit_id != "" else "Add an ingredient"}</h2>
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <div className="row">
                    <label className="field">Unit
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                        </select></label>
                    <label className="field grow-2">Price {per[unit]}<input
                            inputMode="decimal"
                            value={price}
                            placeholder={"0.0015" if unit != "piece" else "0.30"}
                            onInput={lambda (e: any) { price = e.target.value; }}
                        /></label>
                </div>
                <div className="field">
                    <span className="hint">Allergens it contains</span>
                    <div className="chips">
                        {[
                            <button
                                type="button"
                                key={a}
                                className={"chip toggle on" if a in picked else "chip toggle"}
                                aria-pressed={a in picked}
                                onClick={lambda { toggle(a); }}
                            >{a}</button>
                            for a in ALLERGENS
                        ]}
                    </div>
                </div>
                {<div className="notice error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <div className="row">
                    <button type="submit" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if edit_id != "" else "Add to larder")}
                    </button>
                    {<button
                        type="button"
                        className="ghost shrink"
                        onClick={lambda { reset(); }}
                    >Cancel</button>
                        if edit_id != ""
                        else None}
                </div>
            </form>
            <section className="card">
                <div className="row" style={{"marginBottom": "10px", "alignItems": "center"}}>
                    <h2 style={{"margin": "0"}}>{len(items)} {"ingredient"
                            if len(items) == 1
                            else "ingredients"}</h2>
                    <input
                        className="grow-2"
                        placeholder="Search the larder"
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                {<div className="notice info" style={{"marginBottom": "10px"}}>{notice}</div>
                    if notice != ""
                    else None}
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading your larder…" />
                    if loading and len(items) == 0
                    else (
                        <p className="empty">
                            {"Nothing in your larder yet. Add your first ingredient."
                                if len(items) == 0
                                else "No ingredient matches."}
                        </p>
                            if len(shown) == 0
                            else <div className="table-wrap">
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Name</th>
                                            <th>Unit</th>
                                            <th className="num">Price / unit</th>
                                            <th>Allergens</th>
                                            <th>Used in</th>
                                            <th />
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {[
                                            <tr key={i.id}>
                                                <td><strong>{i.name}</strong></td>
                                                <td>{i.unit}</td>
                                                <td className="num">{unit_price(i.price)}</td>
                                                <td>
                                                    <AllergenChips
                                                        items={i.allergens}
                                                        none_label="none"
                                                    />
                                                </td>
                                                <td className="meta">
                                                    {", ".join(i.used_in)
                                                        if len(i.used_in) > 0
                                                        else "—"}
                                                </td>
                                                <td>
                                                    <div className="actions">
                                                        <button
                                                            type="button"
                                                            className="ghost small"
                                                            onClick={lambda { start_edit(i); }}
                                                        >Edit</button>
                                                        <button
                                                            type="button"
                                                            className="danger small"
                                                            onClick={lambda { drop(i) }}
                                                        >Remove</button>
                                                    </div>
                                                </td>
                                            </tr>
                                            for i in shown
                                        ]}
                                    </tbody>
                                </table>
                            </div>
                    )}
            </section>
        </div>
    </div>;
}
