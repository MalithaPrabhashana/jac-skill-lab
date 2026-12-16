impl page -> JsxPage {
    has items: list[IngredientInfo] = [];
    has loading: bool = True;
    has failure: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has allergens: list[str] = [];
    has problem: str = "";
    has told: str = "";
    has saving: bool = False;
    has filter: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            got: list[IngredientInfo] = await list_ingredients();
            items = got;
        } except RemoteError as err {
            failure = f"Couldn't load your larder: {err.detail}";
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
        problem = "";
    }

    def start_edit(it: IngredientInfo) {
        editing = it.id;
        name = it.name;
        unit = it.unit;
        price = str(it.price);
        allergens = it.allergens;
        problem = "";
        told = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        allergens = [x for x in allergens if x != a] if a in allergens else allergens + [a];
    }

    async def submit(e: any) {
        e.preventDefault();
        problem = "";
        told = "";
        amount = parseFloat(price);
        if price.strip() == "" or isNaN(amount) {
            problem = "Enter a price per unit, such as 0.004.";
            return;
        }
        saving = True;
        try {
            done: Outcome = await save_ingredient(editing, name, unit, amount, allergens);
            if done.ok {
                told = done.message;
                reset();
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't save: {err.detail}";
        }
        saving = False;
    }

    async def drop(it: IngredientInfo) {
        if not window.confirm(f"Remove {it.name} from your larder?") {
            return;
        }
        told = "";
        try {
            done: Outcome = await delete_ingredient(it.id);
            if done.ok {
                told = done.message;
                await load();
            } else {
                problem = done.message;
            }
        } except RemoteError as err {
            problem = f"Couldn't remove: {err.detail}";
        }
    }

    shown = [it for it in items if filter.strip().lower() in it.name.lower()];

    form = <form className="card stack" onSubmit={submit}>
        <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
        <div className="row wrap">
            <label className="field grow">Name
                <input
                    value={name}
                    placeholder="e.g. Plain flour"
                    onInput={lambda (e: any) { name = e.target.value; }}
                /></label>
            <label className="field">Unit
                <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                    <option value="g">g</option>
                    <option value="ml">ml</option>
                    <option value="piece">piece</option>
                </select></label>
            <label className="field">Price per {unit}<input
                    value={price}
                    inputMode="decimal"
                    placeholder="0.00"
                    onInput={lambda (e: any) { price = e.target.value; }}
                /></label>
        </div>
        <fieldset className="checks">
            <legend>Contains</legend>
            {[
                <label key={a} className={"check" + (" on" if a in allergens else "")}>
                    <input
                        type="checkbox"
                        checked={a in allergens}
                        onChange={lambda { toggle(a); }}
                    />
                    {a}
                </label>
                for a in ALLERGEN_CHOICES
            ]}
        </fieldset>
        {<div className="error-box" role="alert">{problem}</div> if problem != "" else None}
        <div className="row">
            <button className="btn primary" type="submit" disabled={saving}>
                {"Saving…" if saving else ("Save changes" if editing != "" else "Add to larder")}
            </button>
            {<button className="btn ghost" type="button" onClick={reset}>Cancel</button>
                if editing != ""
                else None}
        </div>
    </form>;

    body = <Spinner label="Loading your larder…" />
        if loading
        else (
            <ErrorBox message={failure} onRetry={load} />
                if failure != ""
                else (
                    <p className="empty">Your larder is empty. Add your first ingredient above.</p>
                        if len(items) == 0
                        else <div className="table-wrap">
                            <table className="table">
                                <thead>
                                    <tr>
                                        <th>Ingredient</th>
                                        <th>Unit</th>
                                        <th className="num">Price per unit</th>
                                        <th>Allergens</th>
                                        <th />
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={it.id}>
                                            <td>{it.name}</td>
                                            <td>{it.unit}</td>
                                            <td className="num">
                                                {f"${it.price:.4f}".rstrip("0").rstrip(".")
                                                    if it.price < 1
                                                    else money(it.price)}
                                            </td>
                                            <td><AllergenTags names={it.allergens} /></td>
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
        );

    return <section className="stack">
        <div className="head">
            <h1>Larder</h1>
            <p
                className="muted"
            >Ingredients you cook with, their price per unit and the allergens they contain.</p>
        </div>
        <Notice message={told} />
        {form}
        <div className="row between">
            <h2>{len(items)} ingredient{"" if len(items) == 1 else "s"}</h2>
            <input
                className="search"
                placeholder="Filter…"
                value={filter}
                onInput={lambda (e: any) { filter = e.target.value; }}
            />
        </div>
        {body}
    </section>;
}
