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
    has notice: str = "";
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as problem {
            load_error = "Couldn't load your larder: " + problem.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def reset_form {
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
        picked = list(it.allergens);
        form_error = "";
        notice = "";
        window.scrollTo({"top": 0, "behavior": "smooth"});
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
        notice = "";
        cost = parseFloat(price);
        if price.strip() == "" or isNaN(cost) {
            form_error = "Enter a price per " + unit + ", such as 0.004.";
            return;
        }
        saving = True;
        try {
            data = IngredientInput(name=name, unit=unit, price=cost, allergens=picked);
            done: Outcome = await save_ingredient(editing, data);
            if done.ok {
                notice = ("Updated " if editing != "" else "Added ") + name.strip() + ".";
                reset_form();
                await load();
            } else {
                form_error = done.error;
            }
        } except RemoteError as problem {
            form_error = "Couldn't save: " + problem.detail;
        }
        saving = False;
    }

    async def drop(it: IngredientView) {
        if not window.confirm(f"Delete {it.name} from your larder?") {
            return;
        }
        notice = "";
        try {
            done: Outcome = await delete_ingredient(it.id);
            if done.ok {
                notice = f"Deleted {it.name}.";
                if editing == it.id {
                    reset_form();
                }
                await load();
            } else {
                notice = done.error;
            }
        } except RemoteError as problem {
            notice = "Couldn't delete: " + problem.detail;
        }
    }

    needle = query.strip().lower();
    shown = [it for it in items if needle == "" or needle in it.name.lower()];

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="muted"
                >The ingredients you cook with, priced per gram, millilitre or piece.</p>
            </div>
        </header>
        <div className="split">
            <section className="card form-card" aria-labelledby="ing-form-title">
                <h2 id="ing-form-title">
                    {"Edit ingredient" if editing != "" else "Add an ingredient"}
                </h2>
                <form className="stack" onSubmit={save}>
                    <label className="field">
                        <span>Name</span>
                        <input
                            value={name}
                            placeholder="Plain flour"
                            onInput={lambda (e: any) { name = e.target.value; }}
                        />
                    </label>
                    <div className="row-2">
                        <label className="field">
                            <span>Unit</span>
                            <select
                                value={unit}
                                onChange={lambda (e: any) { unit = e.target.value; }}
                            >{[<option key={u} value={u}>{u}</option> for u in UNITS]}</select>
                        </label>
                        <label className="field">
                            <span>Price per {unit}</span>
                            <input
                                inputMode="decimal"
                                value={price}
                                placeholder={"0.002" if unit != "piece" else "0.35"}
                                onInput={lambda (e: any) { price = e.target.value; }}
                            />
                        </label>
                    </div>
                    <fieldset className="field">
                        <legend>Allergens it contains</legend>
                        <div className="toggle-group">
                            {[
                                <button
                                    key={a}
                                    type="button"
                                    className={"toggle chip-" + a + (" on" if a in picked else "")}
                                    aria-pressed={a in picked}
                                    onClick={lambda { toggle(a); }}
                                >{a}</button>
                                for a in ALLERGENS
                            ]}
                        </div>
                    </fieldset>
                    {<p className="form-error" role="alert">{form_error}</p>
                        if form_error != ""
                        else None}
                    <div className="actions">
                        <button type="submit" className="btn btn-primary" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add to larder")}
                        </button>
                        {<button
                            type="button"
                            className="btn btn-ghost"
                            onClick={reset_form}
                        >Cancel</button>
                            if editing != ""
                            else None}
                    </div>
                </form>
            </section>
            <section className="card list-card" aria-label="Ingredients">
                <div className="list-head">
                    <h2>{len(items)} {"ingredient" if len(items) == 1 else "ingredients"}</h2>
                    <input
                        className="search"
                        type="search"
                        placeholder="Search"
                        aria-label="Search ingredients"
                        value={query}
                        onInput={lambda (e: any) { query = e.target.value; }}
                    />
                </div>
                {<p className="notice" role="status">{notice}</p> if notice != "" else None}
                <ErrorNote message={load_error} onRetry={load} />
                {<Spinner label="Loading your larder…" /> if loading and len(items) == 0 else None}
                {<EmptyState title="Your larder is empty.">
                    <p
                        className="muted"
                    >Add the ingredients you cook with, or import a recipe and let Larder add them.</p>
                </EmptyState>
                    if not loading and load_error == "" and len(items) == 0
                    else None}
                {<ul className="ing-list">
                    {[
                        <li
                            key={it.id}
                            className={"ing-row" + (" editing" if it.id == editing else "")}
                        >
                            <div className="ing-main">
                                <span className="ing-name">{it.name}</span>
                                <span className="muted small">
                                    {unit_price(it.price, it.unit)}
                                    {(
                                        " · in "
                                        + str(it.used_in)
                                        + (" recipe" if it.used_in == 1 else " recipes")
                                    )
                                        if it.used_in > 0
                                        else ""}
                                </span>
                            </div>
                            <AllergenChips items={it.allergens} />
                            <div className="row-actions">
                                <button
                                    type="button"
                                    className="btn btn-ghost btn-small"
                                    onClick={lambda { start_edit(it); }}
                                >Edit</button>
                                <button
                                    type="button"
                                    className="btn btn-ghost btn-small danger"
                                    onClick={lambda { drop(it) }}
                                >Delete</button>
                            </div>
                        </li>
                        for it in shown
                    ]}
                </ul>
                    if len(shown) > 0
                    else None}
                {<p className="muted">No ingredient matches “{query}”.</p>
                    if len(items) > 0 and len(shown) == 0
                    else None}
            </section>
        </div>
    </div>;
}
