impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has load_error: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has editing: str = "";
    has saving: bool = False;
    has problem: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            found: list[IngredientView] = await list_ingredients();
            items = found;
        } except RemoteError as err {
            load_error = f"Couldn't load your larder: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset {
        name = "";
        unit = "g";
        price = "";
        allergens = [];
        editing = "";
        problem = "";
    }

    def start_edit(it: IngredientView) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        allergens = it.allergens;
        problem = "";
        window.scrollTo(0, 0);
    }

    async def save(e: any) {
        e.preventDefault();
        cost = parseFloat(price);
        if isNaN(cost) {
            problem = "Give a price per unit, such as 0.02.";
            return;
        }
        saving = True;
        problem = "";
        try {
            done: Outcome = Outcome(ok=False);
            if editing == "" {
                done = await add_ingredient(name, unit, cost, allergens);
            } else {
                done = await update_ingredient(editing, name, unit, cost, allergens);
            }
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
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        try {
            done: Outcome = await delete_ingredient(it.id);
            if done.ok {
                await load();
            } else {
                window.alert(done.error);
            }
        } except RemoteError as err {
            window.alert(f"Couldn't remove it: {err.detail}");
        }
    }

    shown = [it for it in items if query.strip().lower() in it.name.lower()];
    return <section className="page">
        <div className="page-head">
            <h1>Larder</h1>
            <p
                className="muted"
            >The ingredients you cook with, what a unit costs, and what's in them.</p>
        </div>
        <form className="card stack" onSubmit={save}>
            <h2>{"Add an ingredient" if editing == "" else "Change ingredient"}</h2>
            <div className="row wrap">
                <label className="field grow">Name
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field">Unit
                    <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                        <option value="g">g</option>
                        <option value="ml">ml</option>
                        <option value="piece">piece</option>
                    </select></label>
                <label className="field">Price per {unit}<input
                        inputMode="decimal"
                        value={price}
                        placeholder="0.002"
                        onInput={lambda (e: any) { price = e.target.value; }}
                    /></label>
            </div>
            <div className="field">Allergens
                <AllergenPicker
                    picked={allergens}
                    onPick={lambda (next: list[str]) { allergens = next; }}
                /></div>
            {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
            <div className="row">
                <button type="submit" className="btn primary" disabled={saving}>
                    {"Saving…"
                        if saving
                        else ("Add to larder" if editing == "" else "Save changes")}
                </button>
                {<button type="button" className="btn ghost" onClick={reset}>Cancel</button>
                    if editing != ""
                    else None}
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
            {<Spinner />
                if loading
                else (
                    <ErrorBox message={load_error} onRetry={load} />
                        if load_error != ""
                        else (
                            <p
                                className="empty"
                            >Nothing here yet. Add your first ingredient above.</p>
                                if len(items) == 0
                                else <div className="table-wrap">
                                    <table className="table">
                                        <thead>
                                            <tr>
                                                <th>Name</th>
                                                <th>Unit</th>
                                                <th className="num">Price / unit</th>
                                                <th>Allergens</th>
                                                <th>Used in</th>
                                                <th></th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {[
                                                <tr key={it.id}>
                                                    <td className="strong">{it.name}</td>
                                                    <td>{it.unit}</td>
                                                    <td className="num">
                                                        {f"${it.price:.4f}".rstrip("0").rstrip(".")}
                                                    </td>
                                                    <td>
                                                        <AllergenChips
                                                            allergens={it.allergens}
                                                            empty="none"
                                                        />
                                                    </td>
                                                    <td className="muted small">
                                                        {", ".join(it.used_in)
                                                            if len(it.used_in) > 0
                                                            else "—"}
                                                    </td>
                                                    <td className="actions">
                                                        <button
                                                            className="btn small ghost"
                                                            onClick={lambda { start_edit(it); }}
                                                        >Edit</button>
                                                        <button
                                                            className="btn small danger"
                                                            onClick={lambda { drop(it) }}
                                                        >Remove</button>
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
    </section>;
}
