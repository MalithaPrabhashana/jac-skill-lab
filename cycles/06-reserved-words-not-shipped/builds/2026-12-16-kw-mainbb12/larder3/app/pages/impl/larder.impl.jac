impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has form_error: str = "";
    has saving: bool = False;
    has row_error: str = "";
    has done: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            load_error = "Couldn't load your larder: " + e.detail;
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
        done = "";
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
        done = "";
        cost = float(price) if price.strip() != "" else -1.0;
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if price.strip() == "" or cost != cost or cost < 0 {
            form_error = "Enter a price of 0 or more.";
            return;
        }
        saving = True;
        try {
            saved: IngredientView = await save_ingredient(editing, name, unit, cost, picked);
            done = ("Updated " if editing != "" else "Added ") + saved.name + ".";
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def remove(i: IngredientView) {
        row_error = "";
        done = "";
        if not window.confirm(f"Delete {i.name} from your larder?") {
            return;
        }
        try {
            await delete_ingredient(i.id);
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            row_error = err.detail;
        }
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                >The ingredients you cook with: what you buy them by, what they cost and what's in them.</p>
            </div>
        </div>
        <div className="grid-2">
            <section className="card" aria-labelledby="larder-list">
                <h2 id="larder-list">Ingredients</h2>
                <Done message={done} />
                <ErrorBox message={row_error} />
                {<Loading text="Loading your larder…" /> if loading else None}
                <ErrorBox message={load_error} onRetry={load} />
                {<p
                    className="empty"
                >Your larder is empty. Add your first ingredient with the form.</p>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                {<div className="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th className="num">Price</th>
                                <th>Allergens</th>
                                <th><span className="sr-only">Actions</span></th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={i.id}>
                                    <td>
                                        <b>{i.name}</b>
                                        {<div className="muted small">in {", ".join(
                                                i.used_in
                                            )}</div>
                                            if len(i.used_in) > 0
                                            else None}
                                    </td>
                                    <td className="num">{money(i.price)} / {i.unit}</td>
                                    <td>
                                        <div className="chips">
                                            {[
                                                <span key={a} className="tag">{a}</span>
                                                for a in i.allergens
                                            ]}
                                            {<span className="muted small">none</span>
                                                if len(i.allergens) == 0
                                                else None}
                                        </div>
                                    </td>
                                    <td>
                                        <div className="actions">
                                            <button
                                                className="btn small"
                                                onClick={lambda { edit(i); }}
                                            >Edit</button>
                                            <button
                                                className="btn small danger"
                                                onClick={lambda { remove(i) }}
                                            >Delete</button>
                                        </div>
                                    </td>
                                </tr>
                                for i in items
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(items) > 0
                    else None}
            </section>
            <section className="card" aria-labelledby="larder-form">
                <h2 id="larder-form">
                    {"Edit ingredient" if editing != "" else "Add an ingredient"}
                </h2>
                <form onSubmit={save}>
                    <div className="field">
                        <label htmlFor="ing-name">Name</label>
                        <input
                            id="ing-name"
                            value={name}
                            placeholder="e.g. Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </div>
                    <div className="row">
                        <div className="field">
                            <label htmlFor="ing-unit">Unit</label>
                            <select
                                id="ing-unit"
                                value={unit}
                                onChange={lambda (e: any) { unit = e.target.value; }}
                            >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                        </div>
                        <div className="field">
                            <label htmlFor="ing-price">Price per {unit}</label>
                            <input
                                id="ing-price"
                                type="number"
                                min="0"
                                step="any"
                                inputMode="decimal"
                                value={price}
                                placeholder="0.00"
                                onInput={lambda (e: any) { price = e.target.value; }}
                            />
                        </div>
                    </div>
                    <div className="field">
                        <span className="label">Contains</span>
                        <div className="chips">
                            {[
                                <label key={a} className={"chip on" if a in picked else "chip"}>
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
                    </div>
                    <ErrorBox message={form_error} />
                    <div className="row">
                        <button className="btn primary" type="submit" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add to larder")}
                        </button>
                        {<button className="btn" type="button" onClick={reset}>Cancel</button>
                            if editing != ""
                            else None}
                    </div>
                </form>
            </section>
        </div>
    </>;
}
