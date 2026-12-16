impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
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
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = "Couldn't load your larder: " + err.detail;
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

    def start_edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = it.allergens;
        form_error = "";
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
        form_error = "";
        cost = 0.0;
        try {
            cost = float(price.strip() or "0");
        } except ValueError {
            form_error = "The price must be a number.";
            return;
        }
        if isNaN(cost) {
            form_error = "The price must be a number.";
            return;
        }
        saving = True;
        try {
            out: Outcome = Outcome(ok=False, error="", id="");
            if editing == "" {
                out = await add_ingredient(name, unit, cost, picked);
            } else {
                out = await update_ingredient(editing, name, unit, cost, picked);
            }
            if out.ok {
                reset();
                await load();
            } else {
                form_error = out.error;
            }
        } except RemoteError as err {
            form_error = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        try {
            out: Outcome = await delete_ingredient(it.id);
            if not out.ok {
                problem = out.error;
            } else {
                if editing == it.id {
                    reset();
                }
                await load();
            }
        } except RemoteError as err {
            problem = "Couldn't remove it: " + err.detail;
        }
    }

    shown = [it for it in items if query.strip().lower() in it.name.lower()];

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients your recipes use, with what they cost and what they contain.</p>
            </div>
        </div>
        <div className="split">
            <form className="card stack" onSubmit={save}>
                <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">
                    <span>Name</span>
                    <input
                        name="ingredient-name"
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
                        >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                    </label>
                    <label className="field">
                        <span>Price per {unit} ($)</span>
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
                            <label key={a} className={"check " + ("on" if a in picked else "")}>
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
                {<p className="error" role="alert">{form_error}</p> if form_error != "" else None}
                <div className="row end">
                    {<button type="button" className="secondary" onClick={reset}>Cancel</button>
                        if editing != ""
                        else None}
                    <button type="submit" className="primary" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add to larder")}
                    </button>
                </div>
            </form>
            <div className="card">
                <div className="row between">
                    <h2>{len(items)} ingredient{"" if len(items) == 1 else "s"}</h2>
                    <input
                        className="search"
                        placeholder="Search"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                <Problem text={problem} retry={load} />
                {<Spinner label="Loading your larder…" /> if loading else None}
                {<p className="empty">Your larder is empty. Add your first ingredient.</p>
                    if not loading and len(items) == 0 and problem == ""
                    else None}
                <ul className="list">
                    {[
                        <li key={it.id} className="list-row">
                            <div className="grow">
                                <strong>{it.name}</strong>
                                <div className="muted small">{unit_price(
                                        it.price
                                    )} per {it.unit}</div>
                            </div>
                            <Chips items={it.allergens} />
                            <div className="row tight">
                                <button
                                    className="ghost small"
                                    onClick={lambda { start_edit(it); }}
                                >Edit</button>
                                <button
                                    className="ghost small danger"
                                    onClick={lambda { drop(it) }}
                                >Remove</button>
                            </div>
                        </li>
                        for it in shown
                    ]}
                </ul>
            </div>
        </div>
    </section>;
}
