impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has load_error: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has problem: str = "";
    has note: str = "";
    has saving: bool = False;
    has query: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            items = await list_ingredients();
        } except RemoteError as err {
            load_error = "Couldn't load your larder: " + err.detail;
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

    def edit(it: IngredientInfo) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        picked = list(it.allergens);
        problem = "";
        note = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        picked = [x for x in picked if x != a] if a in picked else picked + [a];
    }

    async def save(e: any) {
        e.preventDefault();
        problem = "";
        note = "";
        cost = parseFloat(price);
        if isNaN(cost) {
            problem = "Enter a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        try {
            done: Saved = await save_ingredient(editing, name, unit, cost, picked);
            if done.ok {
                note = ("Updated " if editing != "" else "Added ") + name.strip() + ".";
                reset();
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = "Couldn't save: " + err.detail;
        }
        saving = False;
    }

    async def remove(it: IngredientInfo) {
        if not window.confirm(f"Delete {it.name} from your larder?") {
            return;
        }
        note = "";
        problem = "";
        try {
            done: Saved = await delete_ingredient(it.id);
            if done.ok {
                note = f"Deleted {it.name}.";
                if editing == it.id {
                    reset();
                }
                await load();
            } else {
                problem = done.error;
            }
        } except RemoteError as err {
            problem = "Couldn't delete: " + err.detail;
        }
    }

    shown = [it for it in items if query.strip().lower() in it.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p>Ingredients you cook with, priced per gram, millilitre or piece.</p>
            </div>
        </div>
        <div className="two-col">
            <section className="card" aria-labelledby="larder-list">
                <div
                    className="row"
                    style={{"justifyContent": "space-between", "marginBottom": "0.5rem"}}
                >
                    <h2 id="larder-list">Ingredients <span className="muted">({len(
                                items
                            )})</span></h2>
                    <div style={{"flex": "0 1 220px"}}>
                        <label
                            htmlFor="larder-search"
                            className="sr-only"
                        >Search ingredients</label>
                        <input
                            id="larder-search"
                            placeholder="Search…"
                            value={query}
                            onInput={lambda (e: any) { query = e.target.value; }}
                        />
                    </div>
                </div>
                {<Loading /> if loading else None}
                {<ErrorNote text={load_error} on_retry={load} /> if load_error != "" else None}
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
                                <tr key={it.id}>
                                    <td>
                                        <strong>{it.name}</strong>
                                        {<div className="muted small-text">in {it.used_by} recipe{""
                                                if it.used_by == 1
                                                else "s"}</div>
                                            if it.used_by > 0
                                            else None}
                                    </td>
                                    <td className="num">{f"${it.price:.4g}"} / {it.unit}</td>
                                    <td><AllergenTags allergens={it.allergens} /></td>
                                    <td className="num">
                                        <button
                                            type="button"
                                            className="link"
                                            onClick={lambda { edit(it); }}
                                        >Edit</button>
                                        <button
                                            type="button"
                                            className="link danger"
                                            onClick={lambda { remove(it) }}
                                        >Delete</button>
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
                    {"Edit ingredient" if editing != "" else "Add an ingredient"}
                </h2>
                <form onSubmit={save}>
                    <div className="field">
                        <label htmlFor="ing-name">Name</label>
                        <input
                            id="ing-name"
                            value={name}
                            placeholder="Plain flour"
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
                            >
                                <option value="g">g (grams)</option>
                                <option value="ml">ml (millilitres)</option>
                                <option value="piece">piece</option>
                            </select>
                        </div>
                        <div className="field">
                            <label htmlFor="ing-price">Price per {unit}</label>
                            <input
                                id="ing-price"
                                inputMode="decimal"
                                value={price}
                                placeholder="0.002"
                                onInput={lambda (e: any) { price = e.target.value; }}
                            />
                        </div>
                    </div>
                    <fieldset
                        className="field"
                        style={{"border": "none", "padding": 0, "margin": "0 0 0.8rem"}}
                    >
                        <legend
                            style={{"fontWeight": 500, "fontSize": "0.9rem", "marginBottom": "0.3rem"}}
                        >Contains</legend>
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
                                for a in ALL_ALLERGENS
                            ]}
                        </div>
                    </fieldset>
                    {<div className="notice error" role="alert">{problem}</div>
                        if problem != ""
                        else None}
                    {<div className="notice ok" role="status">{note}</div> if note != "" else None}
                    <div className="row">
                        <button type="submit" className="primary" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add to larder")}
                        </button>
                        {<button type="button" onClick={lambda { reset(); }}>Cancel</button>
                            if editing != ""
                            else None}
                    </div>
                </form>
            </section>
        </div>
    </div>;
}
