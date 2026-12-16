impl IngredientForm(start: IngredientInfo | None, onSave: any, onCancel: any = None) -> JsxElement {
    has name: str = start.name if start else "";
    has unit: str = start.unit if start else "g";
    has price: str = str(start.price) if start else "";
    has allergens: list[str] = start.allergens if start else [];
    has error: str = "";
    has busy: bool = False;

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        if name.strip() == "" {
            error = "Give the ingredient a name.";
            return;
        }
        cost = 0.0;
        try {
            cost = float(price.strip());
        } except Exception {
            error = "The price per unit must be a number, such as 0.02.";
            return;
        }
        if cost < 0.0 {
            error = "The price per unit can't be negative.";
            return;
        }
        busy = True;
        said: str = await onSave(name, unit, cost, allergens);
        busy = False;
        if said != "" {
            error = said;
        } elif start is None {
            name = "";
            price = "";
            allergens = [];
            unit = "g";
        }
    }

    return <form className="stack" onSubmit={submit}>
        <div className="row">
            <label className="field" style={{"flex": "2"}}>Name
                <input
                    name="name"
                    value={name}
                    placeholder="e.g. Plain flour"
                    onInput={lambda (e: any) { name = e.target.value; }}
                /></label>
            <label className="field">Unit
                <select
                    name="unit"
                    value={unit}
                    onChange={lambda (e: any) { unit = e.target.value; }}
                >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select></label>
            <label className="field">Price per {unit}<input
                    name="price"
                    inputMode="decimal"
                    value={price}
                    placeholder="0.00"
                    onInput={lambda (e: any) { price = e.target.value; }}
                /></label>
        </div>
        <div className="stack" style={{"gap": "0.35rem"}}>
            <span className="muted small-text">Allergens it contains</span>
            <AllergenPicker
                chosen={allergens}
                options={ALLERGENS}
                onChange={lambda (picked: list[str]) { allergens = picked; }}
            />
        </div>
        {<ErrorBox message={error} /> if error != "" else None}
        <div className="row end">
            {<button type="button" onClick={onCancel}>Cancel</button> if onCancel else None}
            <button className="primary" type="submit" disabled={busy}>
                {"Saving…" if busy else ("Save" if start else "Add ingredient")}
            </button>
        </div>
    </form>;
}

impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has error: str = "";
    has editing: str = "";
    has row_error: str = "";
    has filter: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def add(name: str, unit: str, price: float, allergens: list[str]) -> str {
        try {
            made = await add_ingredient(name, unit, price, allergens);
            items = sorted(
                items + [made], key=lambda (i: IngredientInfo) -> str { i.name.lower() }
            );
            return "";
        } except RemoteError as e {
            return problem(e);
        }
    }

    async def save(id: str, name: str, unit: str, price: float, allergens: list[str]) -> str {
        try {
            changed = await update_ingredient(id, name, unit, price, allergens);
            items = [changed if i.id == id else i for i in items];
            editing = "";
            return "";
        } except RemoteError as e {
            return problem(e);
        }
    }

    async def drop(item: IngredientInfo) {
        row_error = "";
        if not window.confirm(f"Remove {item.name} from your larder?") {
            return;
        }
        try {
            await delete_ingredient(item.id);
            items = [i for i in items if i.id != item.id];
        } except RemoteError as e {
            row_error = problem(e);
        }
    }

    shown = [i for i in items if filter.strip().lower() in i.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="sub"
                >The ingredients you cook with, what they cost and what they contain.</p>
            </div>
        </div>
        <div className="grid-side">
            <div className="card">
                <div className="spread" style={{"marginBottom": "0.5rem"}}>
                    <h2 style={{"margin": 0}}>Ingredients ({len(items)})</h2>
                    <input
                        style={{"maxWidth": "14rem"}}
                        placeholder="Filter…"
                        aria-label="Filter ingredients"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                {<ErrorBox message={row_error} /> if row_error != "" else None}
                {<Loading />
                    if loading
                    else (
                        <ErrorBox message={error} onRetry={load} />
                            if error != ""
                            else (
                                <p
                                    className="empty"
                                >Your larder is empty. Add your first ingredient.</p>
                                    if len(items) == 0
                                    else <div className="table-wrap">
                                        <table>
                                            <thead>
                                                <tr>
                                                    <th>Name</th>
                                                    <th className="num">Price</th>
                                                    <th>Allergens</th>
                                                    <th></th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                {[
                                                    <tr key={i.id}>
                                                        {<td colSpan={4}>
                                                            <IngredientForm
                                                                start={i}
                                                                onSave={lambda (n: str, u: str, p: float, a: list[str]) -> any { save(i.id, n, u, p, a) }}
                                                                onCancel={lambda { editing = ""; }}
                                                            />
                                                        </td>
                                                            if editing == i.id
                                                            else <>
                                                                <td>
                                                                    <strong>{i.name}</strong>
                                                                    {<div
                                                                        className="muted small-text"
                                                                    >in {", ".join(i.used_in)}</div>
                                                                        if len(i.used_in) > 0
                                                                        else None}
                                                                </td>
                                                                <td className="num">{unit_price(
                                                                        i.price
                                                                    )} / {i.unit}</td>
                                                                <td>
                                                                    <AllergenChips
                                                                        allergens={i.allergens}
                                                                        none="—"
                                                                    />
                                                                </td>
                                                                <td className="num">
                                                                    <div className="row end">
                                                                        <button
                                                                            className="small"
                                                                            onClick={lambda { editing = i.id; }}
                                                                        >Edit</button>
                                                                        <button
                                                                            className="small danger"
                                                                            onClick={lambda -> any { drop(i) }}
                                                                        >Remove</button>
                                                                    </div>
                                                                </td>
                                                            </>}
                                                    </tr>
                                                    for i in shown
                                                ]}
                                            </tbody>
                                        </table>
                                    </div>
                            )
                    )}
            </div>
            <div className="card">
                <h2>Add an ingredient</h2>
                <IngredientForm start={None} onSave={add} />
            </div>
        </div>
    </div>;
}
