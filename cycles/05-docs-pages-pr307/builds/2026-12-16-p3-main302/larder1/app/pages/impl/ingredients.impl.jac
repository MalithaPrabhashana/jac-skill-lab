impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has saving: bool = False;
    has form_error: str = "";
    has filter: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    def reset {
        editing = "";
        name = "";
        unit = "g";
        price = "";
        allergens = [];
        form_error = "";
    }

    def edit(i: IngredientInfo) {
        editing = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        allergens = i.allergens;
        form_error = "";
    }

    def toggle(a: str) {
        if a in allergens {
            allergens = [x for x in allergens if x != a];
        } else {
            allergens = allergens + [a];
        }
    }

    async def save(e: any) {
        e.preventDefault();
        cost = parseFloat(price);
        if name.strip() == "" {
            form_error = "Give the ingredient a name.";
            return;
        }
        if isNaN(cost) or cost < 0 {
            form_error = "Enter a price of 0 or more.";
            return;
        }
        saving = True;
        form_error = "";
        try {
            await save_ingredient(editing, name, unit, cost, allergens);
            reset();
            await load();
        } except RemoteError as err {
            form_error = err.detail;
        }
        saving = False;
    }

    async def remove(i: IngredientInfo) {
        if not window.confirm(f"Remove {i.name} from your larder? Recipes that use it lose it.") {
            return;
        }
        try {
            await delete_ingredient(i.id);
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            load_error = err.detail;
        }
    }

    async can with entry {
        await load();
    }

    needle = filter.strip().lower();
    shown = [i for i in items if needle == "" or needle in i.name.lower()];

    return <div className="page">
        <div className="page-head">
            <h1>Ingredients</h1>
            <p
                className="muted"
            >Everything your recipes are made of, with its price per unit and its allergens.</p>
        </div>
        <div className="grid-2">
            <form className="card stack" onSubmit={save}>
                <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        value={name}
                        placeholder="Plain flour"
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
                        <span>{f"Price per {unit}"}</span>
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
                <fieldset className="field">
                    <legend>Allergens</legend>
                    <div className="chips">
                        {[
                            <label
                                key={a}
                                className={"chip check" + (" on" if a in allergens else "")}
                            >
                                <input
                                    type="checkbox"
                                    checked={a in allergens}
                                    onChange={lambda { toggle(a); }}
                                />
                                {a}
                            </label>
                            for a in ALLERGENS
                        ]}
                    </div>
                </fieldset>
                {<div className="error" role="alert">{form_error}</div>
                    if form_error != ""
                    else None}
                <div className="row">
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
            <section className="card">
                <div className="row between">
                    <h2>{f"Your larder ({len(items)})"}</h2>
                    <input
                        className="search"
                        placeholder="Filter…"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                {<Spinner /> if loading and len(items) == 0 else None}
                <ErrorBox message={load_error} onRetry={load} />
                {<Empty>Your larder is empty. Add your first ingredient.</Empty>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                <ul className="list">
                    {[
                        <li key={i.id} className={"item" + (" sel" if i.id == editing else "")}>
                            <div className="grow">
                                <div className="title">{i.name}</div>
                                <div className="muted small">{unit_price(
                                        i.price
                                    )} per {i.unit}</div>
                            </div>
                            <div className="chips">
                                {[
                                    <span key={a} className={"tag al-" + a}>{a}</span>
                                    for a in i.allergens
                                ]}
                            </div>
                            <div className="actions">
                                <button
                                    className="btn ghost small"
                                    onClick={lambda { edit(i); }}
                                >Edit</button>
                                <button
                                    className="btn ghost small danger"
                                    onClick={lambda { remove(i) }}
                                >Remove</button>
                            </div>
                        </li>
                        for i in shown
                    ]}
                </ul>
            </section>
        </div>
    </div>;
}
