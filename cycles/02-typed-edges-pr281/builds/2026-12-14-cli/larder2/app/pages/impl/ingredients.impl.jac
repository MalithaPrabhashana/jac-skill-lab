impl page -> JsxPage {
    has rows: list[IngredientRow] = [];
    has loaded: bool = False;
    has problem: str = "";
    has said: str = "";
    has editing: str = "";
    has name: str = "";
    has unit: str = "g";
    has price: str = "";
    has picked: list[str] = [];
    has busy: bool = False;
    has filter: str = "";

    async def load {
        try {
            got: list[IngredientRow] = await ingredients();
            rows = got;
            problem = "";
        } except RemoteError as err {
            problem = "Couldn't load your larder: " + err.detail;
        }
        loaded = True;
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
    }

    def edit(r: IngredientRow) {
        editing = r.id;
        name = r.name;
        unit = r.unit;
        price = amount(r.price) if r.price >= 0.001 else str(r.price);
        picked = r.allergens;
        said = "";
        window.scrollTo(0, 0);
    }

    def toggle(a: str) {
        if a in picked {
            picked = [x for x in picked if x != a];
        } else {
            picked = picked + [a];
        }
    }

    async def submit(e: any) {
        e.preventDefault();
        cost = float(price) if price.strip() != "" else -1.0;
        if price.strip() == "" or isNaN(cost) {
            said = "";
            problem = "Give a price per unit, such as 0.004.";
            return;
        }
        busy = True;
        try {
            out: Outcome = await save_ingredient(editing, name, unit, cost, picked);
            if out.ok {
                said = out.message;
                problem = "";
                reset();
                await load();
            } else {
                problem = out.message;
                said = "";
            }
        } except RemoteError as err {
            problem = "Couldn't save: " + err.detail;
        }
        busy = False;
    }

    async def drop(r: IngredientRow) {
        if not window.confirm(f"Remove {r.name} from your larder?") {
            return;
        }
        try {
            out: Outcome = await delete_ingredient(r.id);
            if out.ok {
                said = out.message;
                problem = "";
                if editing == r.id {
                    reset();
                }
                await load();
            } else {
                problem = out.message;
                said = "";
            }
        } except RemoteError as err {
            problem = "Couldn't remove: " + err.detail;
        }
    }

    shown = [r for r in rows if filter.strip() == "" or filter.strip().lower() in r.name.lower()];

    return <>
        <div className="page-head">
            <div>
                <h1>Larder</h1>
                <p
                    className="sub"
                >Every ingredient you cook with, its unit, what one unit costs, and its allergens.</p>
            </div>
        </div>
        <Notice text={problem} kind="error" />
        <Notice text={said} kind="ok" />
        <form className="card stack" onSubmit={submit}>
            <h2>{"Change ingredient" if editing != "" else "Add an ingredient"}</h2>
            <div className="row">
                <label className="field">Name
                    <input
                        value={name}
                        placeholder="Plain flour"
                        onInput={lambda (e: any) { name = e.target.value; }}
                    /></label>
                <label className="field narrow">Unit
                    <select value={unit} onChange={lambda (e: any) { unit = e.target.value; }}>
                        {[<option key={u} value={u}>{u}</option> for u in UNITS]}
                    </select></label>
                <label className="field">Price per {unit}<input
                        type="number"
                        min="0"
                        step="any"
                        value={price}
                        placeholder="0.002"
                        onInput={lambda (e: any) { price = e.target.value; }}
                    /></label>
            </div>
            <div className="field">
                <span className="muted">Allergens it contains</span>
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
            </div>
            <div className="row">
                <div className="narrow">
                    <button type="submit" disabled={busy}>
                        {"Saving…"
                            if busy
                            else ("Save changes" if editing != "" else "Add ingredient")}
                    </button>
                </div>
                {<div className="narrow">
                    <button
                        type="button"
                        className="ghost"
                        onClick={lambda { reset(); }}
                    >Cancel</button>
                </div>
                    if editing != ""
                    else None}
            </div>
        </form>
        <div className="card">
            <div className="row" style={{"marginBottom": "0.5rem"}}>
                <h2 style={{"margin": "0"}}>{f"{len(rows)} ingredients"}</h2>
                <input
                    placeholder="Search"
                    value={filter}
                    onInput={lambda (e: any) { filter = e.target.value; }}
                />
            </div>
            {<Loading />
                if not loaded
                else (
                    <p className="empty">Nothing here yet. Add your first ingredient above.</p>
                        if len(shown) == 0
                        else <div className="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Name</th>
                                        <th>Unit</th>
                                        <th className="num">Price per unit</th>
                                        <th>Allergens</th>
                                        <th />
                                    </tr>
                                </thead>
                                <tbody>
                                    {[
                                        <tr key={r.id}>
                                            <td><strong>{r.name}</strong></td>
                                            <td>{r.unit}</td>
                                            <td className="num">{unit_price(r.price)}</td>
                                            <td><Chips items={r.allergens} empty="none" /></td>
                                            <td className="right">
                                                <button
                                                    className="ghost small"
                                                    onClick={lambda { edit(r); }}
                                                >Edit</button>
                                                {" "}
                                                <button
                                                    className="danger small"
                                                    onClick={lambda { drop(r) }}
                                                >Remove</button>
                                            </td>
                                        </tr>
                                        for r in shown
                                    ]}
                                </tbody>
                            </table>
                        </div>
                )}
        </div>
    </>;
}
