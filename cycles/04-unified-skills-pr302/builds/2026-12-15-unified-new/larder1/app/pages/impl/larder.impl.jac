impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has form_error: str = "";
    has saving: bool = False;
    has filter_text: str = "";
    has list_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = "Could not load your larder: " + err.detail;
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

    def start_edit(it: IngredientInfo) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = String(it.price);
        allergens = it.allergens;
        form_error = "";
        window.scrollTo({"top": 0, "behavior": "smooth"});
    }

    async def save(e: any) {
        e.preventDefault();
        cost: float = parseFloat(price);
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if price.strip() == "" or isNaN(cost) or cost < 0 {
            form_error = "Enter a price per unit of 0 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            if editing == "" {
                await add_ingredient(name, unit, cost, allergens);
            } else {
                await update_ingredient(editing, name, unit, cost, allergens);
            }
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def drop(it: IngredientInfo) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        list_error = "";
        try {
            await delete_ingredient(it.id);
            if editing == it.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            list_error = err.detail;
        }
    }

    needle = filter_text.strip().lower();
    shown = [it for it in items if needle == "" or needle in it.name.lower()];

    return <section className="page">
        <div className="page-head">
            <h1>Larder</h1>
            <p
                className="muted"
            >The ingredients you cook with, what they cost per unit, and their allergens.</p>
        </div>
        <form className="card form" onSubmit={save}>
            <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
            <div className="grid-3">
                <label className="field">
                    <span>Name</span>
                    <input
                        name="name"
                        value={name}
                        placeholder="e.g. Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    />
                </label>
                <label className="field">
                    <span>Unit</span>
                    <select
                        name="unit"
                        value={unit}
                        onChange={lambda (e: any) { unit = e.target.value; }}
                    >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                </label>
                <label className="field">
                    <span>Price per {unit}</span>
                    <input
                        name="price"
                        type="number"
                        min="0"
                        step="any"
                        inputMode="decimal"
                        value={price}
                        placeholder="0.00"
                        onInput={lambda (e: any) { price = e.target.value; }}
                    />
                </label>
            </div>
            <div className="field">
                <span>Allergens it contains</span>
                <AllergenPicker
                    value={allergens}
                    onChange={lambda (v: list[str]) { allergens = v; }}
                />
            </div>
            <Notice message={form_error} />
            <div className="actions">
                <button className="btn primary" type="submit" disabled={saving}>
                    {"Saving…"
                        if saving
                        else ("Save changes" if editing != "" else "Add ingredient")}
                </button>
                {<button className="btn ghost" type="button" onClick={reset}>Cancel</button>
                    if editing != ""
                    else None}
            </div>
        </form>
        <div className="card">
            <div className="row between">
                <h2>Your ingredients <span className="count">{len(items)}</span></h2>
                <input
                    className="search"
                    placeholder="Filter…"
                    aria-label="Filter ingredients"
                    value={filter_text}
                    onInput={lambda (e: any) { filter_text = e.target.value; }}
                />
            </div>
            {<Loading /> if loading and len(items) == 0 else None}
            <Notice message={load_error} onRetry={load} />
            <Notice message={list_error} tone="warn" />
            {<p className="muted empty">Nothing here yet. Add your first ingredient above.</p>
                if not loading and load_error == "" and len(items) == 0
                else None}
            {<div className="table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Unit</th>
                            <th className="num">Price per unit</th>
                            <th>Allergens</th>
                            <th />
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={it.id} className={"editing" if it.id == editing else ""}>
                                <td data-label="Name"><strong>{it.name}</strong></td>
                                <td data-label="Unit">{it.unit}</td>
                                <td data-label="Price" className="num">{money(it.price)}</td>
                                <td data-label="Allergens">
                                    <AllergenChips items={it.allergens} empty="none" />
                                </td>
                                <td className="row-actions">
                                    <button
                                        className="btn ghost small"
                                        onClick={lambda { start_edit(it); }}
                                    >Edit</button>
                                    <button
                                        className="btn ghost small danger"
                                        onClick={lambda { drop(it) }}
                                    >Remove</button>
                                </td>
                            </tr>
                            for it in shown
                        ]}
                    </tbody>
                </table>
            </div>
                if len(shown) > 0
                else None}
        </div>
    </section>;
}
