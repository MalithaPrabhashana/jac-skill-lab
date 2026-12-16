impl page -> JsxPage {
    has items: list[IngredientView] = [];
    has loading: bool = True;
    has problem: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has formProblem: str = "";
    has saving: bool = False;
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
        picked = [];
        formProblem = "";
    }

    def edit(i: IngredientView) {
        editing = i.id;
        name = i.name;
        unit = i.unit;
        price = str(i.price);
        picked = i.allergens;
        formProblem = "";
    }

    def toggle(a: str) {
        picked = [x for x in picked if x != a] if a in picked else picked + [a];
    }

    async def save(e: any) {
        e.preventDefault();
        cost = 0.0;
        try {
            cost = float(price.strip() or "0");
        } except Exception {
            formProblem = "The price must be a number.";
            return;
        }
        if cost != cost {
            formProblem = "The price must be a number.";
            return;
        }
        saving = True;
        formProblem = "";
        try {
            await save_ingredient(editing, name, unit, cost, picked);
            reset();
            await load();
        } except RemoteError as err {
            formProblem = err.detail;
        }
        saving = False;
    }

    async def drop(i: IngredientView) {
        if not window.confirm(f"Remove {i.name} from your larder?") {
            return;
        }
        try {
            await delete_ingredient(i.id);
            if editing == i.id {
                reset();
            }
            await load();
        } except RemoteError as err {
            problem = err.detail;
        }
    }

    shown = [i for i in items if filter.strip().lower() in i.name.lower()];

    return <div>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="sub"
                >The ingredients your recipes use, with what they cost and the allergens in them.</p>
            </div>
        </div>
        <div className="grid-2">
            <section className="card">
                <div className="spread" style={{"marginBottom": "0.5rem"}}>
                    <h2 style={{"margin": 0}}>{len(items)} ingredient{""
                            if len(items) == 1
                            else "s"}</h2>
                    <input
                        placeholder="Search"
                        aria-label="Search ingredients"
                        value={filter}
                        onInput={lambda (e: any) { filter = e.target.value; }}
                    />
                </div>
                <Problem message={problem} onRetry={load} />
                {<Loading /> if loading else None}
                {<p
                    className="empty"
                >Your larder is empty. Add your first ingredient with the form.</p>
                    if not loading and len(items) == 0 and problem == ""
                    else None}
                {<div className="table-wrap">
                    <table className="list">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th className="num">Price</th>
                                <th>Allergens</th>
                                <th />
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={i.id}>
                                    <td>
                                        <strong>{i.name}</strong>
                                        <div className="muted" style={{"fontSize": "0.8rem"}}>
                                            {"used in " + ", ".join(i.used_in)
                                                if len(i.used_in) > 0
                                                else "not used yet"}
                                        </div>
                                    </td>
                                    <td className="num">{unit_price(i.price)} / {i.unit}</td>
                                    <td><Allergens names={i.allergens} empty="none" /></td>
                                    <td className="num">
                                        <span
                                            className="row"
                                            style={{"justifyContent": "flex-end", "flexWrap": "nowrap"}}
                                        >
                                            <button
                                                className="small"
                                                onClick={lambda { edit(i); }}
                                            >Edit</button>
                                            <button
                                                className="small danger"
                                                aria-label={"Remove " + i.name}
                                                onClick={lambda { drop(i) }}
                                            >Remove</button>
                                        </span>
                                    </td>
                                </tr>
                                for i in shown
                            ]}
                        </tbody>
                    </table>
                </div>
                    if len(shown) > 0
                    else None}
            </section>
            <section className="card">
                <h2>{"Edit ingredient" if editing != "" else "Add an ingredient"}</h2>
                <form className="stack" onSubmit={save}>
                    <label className="field">Name
                        <input
                            value={name}
                            placeholder="e.g. Plain flour"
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
                        <label className="field" style={{"flex": "2"}}>Price per {unit} ($)
                            <input
                                value={price}
                                inputMode="decimal"
                                placeholder="0.004"
                                onInput={lambda (e: any) { price = e.target.value; }}
                            /></label>
                    </div>
                    <fieldset style={{"border": "none", "padding": 0, "margin": 0}}>
                        <legend
                            className="muted"
                            style={{"fontSize": "0.85rem", "fontWeight": 500, "marginBottom": "0.3rem"}}
                        >Allergens it contains</legend>
                        <div className="checks">
                            {[
                                <label key={a}>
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
                    {<div className="notice error" role="alert">{formProblem}</div>
                        if formProblem != ""
                        else None}
                    <div className="row">
                        <button type="submit" className="primary" disabled={saving}>
                            {"Saving…"
                                if saving
                                else ("Save changes" if editing != "" else "Add to larder")}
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
