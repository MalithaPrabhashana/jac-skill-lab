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
    has search: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await ingredients();
        } except RemoteError as failure {
            load_error = "Couldn't load your larder: " + failure.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def clear {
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
    }

    def toggle(a: str) {
        if a in picked {
            picked = [x for x in picked if x != a];
        } else {
            picked = picked + [a];
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        cost = parseFloat(price);
        if price.strip() == "" or isNaN(cost) {
            form_error = "Enter a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            r: Outcome = await save_ingredient(editing, name, unit, cost, picked);
            if r.ok {
                clear();
                await load();
            } else {
                form_error = r.error;
            }
        } except RemoteError as failure {
            form_error = "Couldn't save: " + failure.detail;
        }
        saving = False;
    }

    async def drop(i: IngredientView) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        try {
            r: Outcome = await delete_ingredient(i.id);
            if r.ok {
                if editing == i.id {
                    clear();
                }
                await load();
            } else {
                load_error = r.error;
            }
        } except RemoteError as failure {
            load_error = "Couldn't remove it: " + failure.detail;
        }
    }

    wanted = search.strip().lower();
    shown = [i for i in items if wanted == "" or wanted in i.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p>The ingredients your recipes are made of, with what a unit costs.</p>
            </div>
        </div>
        <div className="grid-2">
            <section className="card" aria-labelledby="have">
                <div className="card-head">
                    <h2 id="have">Ingredients <span className="muted small">({len(
                                items
                            )})</span></h2>
                    <input
                        type="search"
                        placeholder="Search…"
                        aria-label="Search ingredients"
                        style={{"maxWidth": "220px"}}
                        value={search}
                        onInput={lambda (e: any) { search = e.target.value; }}
                    />
                </div>
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading your larder…" />
                    if loading
                    else (
                        <div
                            className="empty"
                        >Your larder is empty. Add your first ingredient with the form.</div>
                            if len(items) == 0
                            else (
                                <div className="empty">No ingredient matches "{search}".</div>
                                    if len(shown) == 0
                                    else <div className="table-wrap">
                                        <table className="table">
                                            <thead>
                                                <tr>
                                                    <th>Name</th>
                                                    <th className="num">Price</th>
                                                    <th>Allergens</th>
                                                    <th>
                                                        <span className="sr-only">Actions</span>
                                                    </th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {[
                                                    <tr key={i.id}>
                                                        <td>
                                                            <strong>{i.name}</strong>
                                                            {<div
                                                                className="muted small"
                                                            >in {", ".join(i.used_by)}</div>
                                                                if len(i.used_by) > 0
                                                                else None}
                                                        </td>
                                                        <td className="num">{unit_price(
                                                                i.price
                                                            )} <span
                                                                className="muted small"
                                                            >/ {i.unit}</span></td>
                                                        <td>
                                                            <AllergenChips
                                                                allergens={i.allergens}
                                                            />
                                                        </td>
                                                        <td className="row-actions">
                                                            <button
                                                                className="ghost small"
                                                                onClick={lambda { edit(i); }}
                                                            >Edit</button>
                                                            <button
                                                                className="ghost small danger"
                                                                onClick={lambda { drop(i) }}
                                                            >Remove</button>
                                                        </td>
                                                    </tr>
                                                    for i in shown
                                                ]}
                                            </tbody>
                                        </table>
                                    </div>
                            )
                    )}
            </section>
            <section className="card" aria-labelledby="formhead">
                <h2 id="formhead" style={{"marginBottom": "0.85rem"}}>
                    {"Edit ingredient" if editing != "" else "Add an ingredient"}
                </h2>
                <form className="form" onSubmit={submit}>
                    <label>Name
                        <input
                            value={name}
                            placeholder="e.g. Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <div className="field-row">
                        <label>Unit
                            <select
                                value={unit}
                                onChange={lambda (e: any) { unit = e.target.value; }}
                            >
                                {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                            </select></label>
                        <label>Price per {unit}<input
                                inputMode="decimal"
                                value={price}
                                placeholder="0.002"
                                onInput={lambda (e: any) { price = e.target.value; }}
                            /></label>
                    </div>
                    <fieldset>
                        <legend>Allergens it contains</legend>
                        <div className="checks">
                            {[
                                <label key={a} className="check">
                                    <input
                                        type="checkbox"
                                        checked={a in picked}
                                        onChange={lambda { toggle(a); }}
                                    />
                                    {a}
                                </label>
                                for a in ALLERGENS
                            ]}
                        </div>
                    </fieldset>
                    <ErrorNote message={form_error} />
                    <div className="actions">
                        <button className="primary" type="submit" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add to larder")}
                        </button>
                        {<button type="button" onClick={clear}>Cancel</button>
                            if editing != ""
                            else None}
                    </div>
                </form>
            </section>
        </div>
    </>;
}
