impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has saving: bool = False;
    has formProblem: str = "";
    has filter: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            problem = f"Couldn't load your larder: {err.detail}";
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
        formProblem = "";
    }

    def edit(v: IngredientView) {
        editing = v.id;
        name = v.name;
        unit = v.unit;
        price = str(v.price);
        allergens = v.allergens;
        formProblem = "";
        window.scrollTo(0, 0);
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
        formProblem = "";
        amount = 0.0;
        try {
            amount = float(price.strip());
        } except ValueError {
            formProblem = "Price per unit must be a number, such as 0.004.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_ingredient(editing, name, unit, amount, allergens);
            if done.ok {
                reset();
                await load();
            } else {
                formProblem = done.error;
            }
        } except RemoteError as err {
            formProblem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def drop(v: IngredientView) {
        if not window.confirm(f"Remove {v.name} from your larder?") {
            return;
        }
        try {
            done: Outcome = await delete_ingredient(v.id);
            if done.ok {
                if editing == v.id {
                    reset();
                }
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't remove it: {err.detail}";
        }
    }

    shown = [v for v in items if filter.strip().lower() in v.name.lower()];
    return <section className="page">
        <div className="page-head">
            <h1>Larder</h1>
            <p className="muted">The ingredients your recipes use, each priced per unit.</p>
        </div>
        <div className="split">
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
                <div className="row2">
                    <label className="field">
                        <span>Unit</span>
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                        </select>
                    </label>
                    <label className="field">
                        <span>Price per {unit}</span>
                        <input
                            value={price}
                            inputMode="decimal"
                            placeholder={"0.002" if unit != "piece" else "0.30"}
                            onInput={lambda (e: any) { price = e.target.value; }}
                        />
                    </label>
                </div>
                <p className="hint">Flour at $2.00 a kilo is 0.002 per g.</p>
                <fieldset className="field">
                    <legend>Allergens it contains</legend>
                    <div className="checks">
                        {[
                            <label key={a} className={"check" + (" on" if a in allergens else "")}>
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
                <Problem message={formProblem} />
                <div className="actions">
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
            <div className="card">
                <div className="list-head">
                    <h2>{len(items)} ingredient{"" if len(items) == 1 else "s"}</h2>
                    <input
                        className="search"
                        placeholder="Filter"
                        aria-label="Filter ingredients"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                <Problem message={problem} onRetry={load} />
                {<Loading />
                    if loading
                    else (
                        <p className="empty">Your larder is empty. Add your first ingredient.</p>
                            if len(items) == 0
                            else <ul className="rows">
                                {[
                                    <li
                                        key={v.id}
                                        className={"row" + (" editing" if v.id == editing else "")}
                                    >
                                        <div className="row-main">
                                            <strong>{v.name}</strong>
                                            <span className="muted">{unit_price(
                                                    v.price
                                                )} per {v.unit}</span>
                                            <Chips items={v.allergens} />
                                            {<span className="hint">Used in {", ".join(
                                                    v.used_in
                                                )}</span>
                                                if len(v.used_in) > 0
                                                else None}
                                        </div>
                                        <div className="row-actions">
                                            <button
                                                className="btn small"
                                                type="button"
                                                onClick={lambda { edit(v); }}
                                            >Edit</button>
                                            <button
                                                className="btn small danger"
                                                type="button"
                                                onClick={lambda { drop(v) }}
                                            >Remove</button>
                                        </div>
                                    </li>
                                    for v in shown
                                ]}
                            </ul>
                    )}
            </div>
        </div>
    </section>;
}
