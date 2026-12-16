impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has saving: bool = False;
    has problem: str = "";
    has said: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = f"Couldn't load your ingredients: {err.detail}";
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
        allergens = [];
        problem = "";
    }

    def start_edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        allergens = it.allergens;
        problem = "";
        said = "";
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
        cost = parseFloat(price);
        if name.strip() == "" {
            problem = "Give the ingredient a name.";
            return;
        }
        if isNaN(cost) or cost < 0 {
            problem = "Enter a price per unit, such as 0.004 for a gram.";
            return;
        }
        saving = True;
        problem = "";
        try {
            out: Outcome = Outcome(ok=False);
            if editing != "" {
                out = await update_ingredient(editing, name, unit, cost, allergens);
            } else {
                out = await add_ingredient(name, unit, cost, allergens);
            }
            if out.ok {
                said = f"Saved {name.strip()}.";
                clear();
                await load();
            } else {
                problem = out.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        try {
            out = await delete_ingredient(it.id);
            if out.ok {
                said = f"Removed {it.name}.";
                if editing == it.id {
                    clear();
                }
                await load();
            } else {
                said = "";
                load_error = out.error;
            }
        } except RemoteError as err {
            load_error = f"Couldn't remove it: {err.detail}";
        }
    }

    needle = query.strip().lower();
    shown = [it for it in items if needle == "" or needle in it.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Ingredients</h1>
                <p>Everything your recipes are made from, with what it costs per unit.</p>
            </div>
        </div>
        <div className="grid-side">
            <form
                className="card stack"
                onSubmit={save}
                aria-label={"Edit ingredient" if editing != "" else "Add ingredient"}
            >
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <div className="grid-2">
                    <label className="field">Unit
                        <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                            {[<option key={u} value={u}>{u}</option> for u in UNIT_CHOICES]}
                        </select></label>
                    <label className="field">Price per {unit}<input
                            inputMode="decimal"
                            value={price}
                            placeholder={"0.002" if unit != "piece" else "0.35"}
                            onInput={lambda (e: any) { price = e.target.value; }}
                        /></label>
                </div>
                <fieldset className="stack" style={{"border": "none", "padding": 0, "margin": 0}}>
                    <legend
                        className="field"
                        style={{"fontSize": "0.9rem", "fontWeight": 500, "marginBottom": "0.3rem"}}
                    >Contains</legend>
                    <div className="checks">
                        {[
                            <label key={a} className={"check on" if a in allergens else "check"}>
                                <input
                                    type="checkbox"
                                    checked={a in allergens}
                                    onChange={lambda { toggle(a); }}
                                />
                                {a}
                            </label>
                            for a in ALLERGEN_CHOICES
                        ]}
                    </div>
                </fieldset>
                {<div className="notice error" role="alert">{problem}</div>
                    if problem != ""
                    else None}
                <div className="row">
                    <button type="submit" disabled={saving}>
                        {"Saving…"
                            if saving
                            else ("Save changes" if editing != "" else "Add ingredient")}
                    </button>
                    {<button
                        type="button"
                        className="ghost"
                        onClick={lambda { clear(); }}
                    >Cancel</button>
                        if editing != ""
                        else None}
                </div>
            </form>
            <section className="card stack">
                <div className="spread">
                    <h2>Your larder <span className="muted small-text">({len(items)})</span></h2>
                    <input
                        style={{"maxWidth": "220px"}}
                        type="search"
                        placeholder="Search"
                        aria-label="Search ingredients"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                {<div className="notice ok" role="status">{said}</div> if said != "" else None}
                <ErrorNote message={load_error} onRetry={load} />
                {<Loading label="Loading ingredients…" /> if loading and len(items) == 0 else None}
                {<p
                    className="empty"
                >Your larder is empty. Add your first ingredient, or import a recipe with AI.</p>
                    if not loading and len(items) == 0 and load_error == ""
                    else None}
                {<div className="table-wrap">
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
                                <tr key={it.id}>
                                    <td><strong>{it.name}</strong></td>
                                    <td className="num">{money(it.price)} / {it.unit}</td>
                                    <td>
                                        <AllergenChips items={it.allergens} none_label="none" />
                                    </td>
                                    <td className="num">
                                        <span
                                            className="row"
                                            style={{"justifyContent": "flex-end"}}
                                        >
                                            <button
                                                className="ghost small"
                                                onClick={lambda { start_edit(it); }}
                                                aria-label={"Edit " + it.name}
                                            >Edit</button>
                                            <button
                                                className="danger small"
                                                onClick={lambda { drop(it) }}
                                                aria-label={"Remove " + it.name}
                                            >Remove</button>
                                        </span>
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
        </div>
    </>;
}
