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
    has problem: str = "";
    has filter: str = "";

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
        editing = "";
        name = "";
        unit = "g";
        price = "";
        picked = [];
        problem = "";
    }

    def edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = it.allergens;
        problem = "";
    }

    def toggle(a: str) {
        picked = [x for x in picked if x != a] if a in picked else picked + [a];
    }

    async def save(e: any) {
        e.preventDefault();
        cost = float(price) if price.strip() != "" else -1.0;
        if price.strip() == "" or isNaN(cost) {
            problem = "Give a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        problem = "";
        try {
            done = await save_ingredient(editing, name, unit, cost, picked);
            if done.ok {
                reset();
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm(
            f"Delete {it.name} from your larder? Recipes that use it will lose it."
        ) {
            return;
        }
        try {
            done = await delete_ingredient(it.id);
            if not done.ok {
                load_error = done.error;
            }
            if editing == it.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            load_error = f"Couldn't delete: {err.detail}";
        }
    }

    shown = [
        it
        for it in items
        if filter.strip() == "" or filter.strip().lower() in it.name.lower()
    ];

    return <div>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p>The ingredients your recipes are made from, with what they cost.</p>
            </div>
        </div>
        <div className="grid">
            <section className="card" aria-labelledby="larder-list">
                <div className="spread">
                    <h2 id="larder-list">Ingredients {<span className="muted small">({len(
                                items
                            )})</span>
                            if len(items) > 0
                            else None}</h2>
                    <input
                        style={{"maxWidth": "220px"}}
                        placeholder="Filter…"
                        aria-label="Filter ingredients"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                <Notice text={load_error} onRetry={load} />
                {<Spinner label="Loading ingredients…" /> if loading and len(items) == 0 else None}
                {<p
                    className="empty"
                >Your larder is empty. Add your first ingredient with the form.</p>
                    if not loading and len(items) == 0 and load_error == ""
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
                                <tr key={it.id}>
                                    <td>
                                        <b>{it.name}</b>
                                        {<div className="small muted">in {", ".join(
                                                it.used_by
                                            )}</div>
                                            if len(it.used_by) > 0
                                            else None}
                                    </td>
                                    <td className="num">{unit_price(it.price)} / {it.unit}</td>
                                    <td><AllergenTags items={it.allergens} /></td>
                                    <td className="num">
                                        <div className="row" style={{"justifyContent": "flex-end"}}>
                                            <button
                                                className="small"
                                                type="button"
                                                onClick={lambda { edit(it); }}
                                            >Edit</button>
                                            <button
                                                className="small danger"
                                                type="button"
                                                onClick={lambda { drop(it) }}
                                                aria-label={f"Delete {it.name}"}
                                            >Delete</button>
                                        </div>
                                    </td>
                                </tr>
                                for it in shown
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(items) > 0
                    else None}
            </section>
            <section className="card" aria-labelledby="larder-form">
                <h2 id="larder-form">
                    {"Change ingredient" if editing != "" else "Add an ingredient"}
                </h2>
                <form className="stack" onSubmit={save}>
                    <label className="field">Name
                        <input
                            value={name}
                            placeholder="Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        /></label>
                    <div className="row" style={{"alignItems": "flex-end"}}>
                        <label className="field" style={{"flex": "1"}}>Unit
                            <select
                                value={unit}
                                onChange={lambda (e: any) { unit = e.target.value; }}
                            >
                                {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                            </select></label>
                        <label className="field" style={{"flex": "2"}}>Price per {unit}<input
                                inputMode="decimal"
                                value={price}
                                placeholder={"0.002" if unit != "piece" else "0.35"}
                                onInput={lambda (e: any) { price = e.target.value; }}
                            /></label>
                    </div>
                    <fieldset style={{"border": "0", "padding": "0", "margin": "0"}}>
                        <legend
                            className="small muted"
                            style={{"fontWeight": "600", "marginBottom": "0.35rem"}}
                        >Contains</legend>
                        <div className="checks">
                            {[
                                <label key={a} className={"check on" if a in picked else "check"}>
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
                    {<div className="notice error" role="alert">{problem}</div>
                        if problem != ""
                        else None}
                    <div className="row">
                        <button className="primary" type="submit" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add ingredient")}
                        </button>
                        {<button type="button" onClick={reset}>Cancel</button>
                            if editing != ""
                            else None}
                    </div>
                </form>
            </section>
        </div>
    </div>;
}
