impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has failure: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has saving: bool = False;
    has note: str = "";
    has note_ok: bool = True;
    has query: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            failure = "Couldn't load your larder: " + str(err.detail);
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
    }

    def start_edit(it: IngredientInfo) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = it.allergens;
        note = "";
        window.scrollTo(0, 0);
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
        cost = 0.0;
        try {
            cost = float(price.strip() if price.strip() != "" else "0");
        } except ValueError {
            note = "The price must be a number, such as 0.004.";
            note_ok = False;
            return;
        }
        saving = True;
        note = "";
        try {
            res: Outcome = await (
                update_ingredient(editing, name, unit, cost, picked)
                    if editing != ""
                    else add_ingredient(name, unit, cost, picked)
            );
            note = res.message;
            note_ok = res.ok;
            if res.ok {
                reset();
                items = await list_ingredients();
            }
        } except RemoteError as err {
            note = "Couldn't save: " + str(err.detail);
            note_ok = False;
        }
        saving = False;
    }

    async def remove(it: IngredientInfo) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        try {
            res: Outcome = await delete_ingredient(it.id);
            note = res.message;
            note_ok = res.ok;
            if res.ok {
                if editing == it.id {
                    reset();
                }
                items = await list_ingredients();
            }
        } except RemoteError as err {
            note = "Couldn't remove it: " + str(err.detail);
            note_ok = False;
        }
    }

    needle = query.strip().lower();
    shown = [it for it in items if needle == "" or needle in it.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients you cook with, what each costs per unit, and the allergens in it.</p>
            </div>
        </div>
        <div className="grid two">
            <form
                className="card stack"
                onSubmit={save}
                aria-label={"Edit ingredient" if editing != "" else "Add ingredient"}
            >
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="e.g. Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <div className="row">
                    <label className="field">
                        <span>Unit</span>
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                        </select>
                    </label>
                    <label className="field grow">
                        <span>Price per {unit} ($)</span>
                        <input
                            inputMode="decimal"
                            value={price}
                            placeholder="e.g. 0.003"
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
                                <span>{a}</span>
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </fieldset>
                <Notice message={note} ok={note_ok} />
                <div className="row">
                    <button type="submit" className="btn primary" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add ingredient")}
                    </button>
                    {<button
                        type="button"
                        className="btn ghost"
                        onClick={lambda { reset(); }}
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
                        type="search"
                        placeholder="Filter"
                        aria-label="Filter ingredients"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                {<Spinner label="Loading your larder…" />
                    if loading
                    else (
                        <ErrorNote message={failure} onRetry={load} />
                            if failure != ""
                            else (
                                <p className="empty">
                                    {"Nothing here yet. Add your first ingredient."
                                        if len(items) == 0
                                        else "No ingredient matches."}
                                </p>
                                    if len(shown) == 0
                                    else <div className="table-wrap">
                                        <table className="table">
                                            <thead>
                                                <tr>
                                                    <th>Name</th>
                                                    <th>Price</th>
                                                    <th>Allergens</th>
                                                    <th>Used in</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {[
                                                    <tr
                                                        key={it.id}
                                                        className={"editing" if it.id == editing else ""}
                                                    >
                                                        <td className="strong">{it.name}</td>
                                                        <td className="num">{money(
                                                                it.price
                                                            )} / {it.unit}</td>
                                                        <td>
                                                            <AllergenChips items={it.allergens} />
                                                        </td>
                                                        <td className="muted small">
                                                            {", ".join(it.used_by)
                                                                if len(it.used_by) > 0
                                                                else "—"}
                                                        </td>
                                                        <td className="actions">
                                                            <button
                                                                type="button"
                                                                className="btn small ghost"
                                                                onClick={lambda { start_edit(it); }}
                                                            >Edit</button>
                                                            <button
                                                                type="button"
                                                                className="btn small ghost danger"
                                                                onClick={lambda { remove(it) }}
                                                            >Delete</button>
                                                        </td>
                                                    </tr>
                                                    for it in shown
                                                ]}
                                            </tbody>
                                        </table>
                                    </div>
                            )
                    )}
            </div>
        </div>
    </section>;
}
