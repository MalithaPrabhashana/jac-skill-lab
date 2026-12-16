impl money(x: float) -> str {
    return f"{x:,.2f}";
}

impl amount(x: float, unit: str) -> str {
    if unit == "piece" {
        n = f"{x:.2f}".rstrip("0").rstrip(".");
        return n + (" piece" if x == 1.0 else " pieces");
    }
    if x >= 1000.0 {
        big = f"{x / 1000.0:.2f}".rstrip("0").rstrip(".");
        return big + (" kg" if unit == "g" else " l");
    }
    return f"{x:.1f}".rstrip("0").rstrip(".") + " " + unit;
}

impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            data = await shopping_list();
        } except RemoteError as e {
            load_error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if load_error != "" {
        return <section className="page">
            <h1>Shopping list</h1>
            <div className="alert error" role="alert">
                <span>{load_error}</span>
                <button className="small" onClick={load}>Retry</button>
            </div>
        </section>;
    }
    if data is None {
        return <section className="page">
            <h1>Shopping list</h1>
            <p className="muted">Working out what the week needs…</p>
        </section>;
    }
    s: ShoppingList = data;
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">
                    {f"For {s.meals} planned meal"
                        + ("" if s.meals == 1 else "s")
                        + ", with every recipe they use expanded."}
                </p>
            </div>
            <div className="actions">
                <Link to="/plan" className="btn-link">← Week plan</Link>
                {<button onClick={lambda { window.print(); }}>Print</button>
                    if len(s.lines) > 0
                    else None}
            </div>
        </div>
        {<div className="empty card">
            <p><strong>Nothing to buy yet.</strong></p>
            <p className="muted">Put recipes on your <Link
                    to="/plan"
                >week plan</Link> and their ingredients add up here.</p>
        </div>
            if len(s.lines) == 0
            else (<div className="card shop">
                <table className="shop-table">
                    <thead>
                        <tr>
                            <th scope="col">Ingredient</th>
                            <th scope="col" className="r">Quantity</th>
                            <th scope="col" className="r">Cost</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={l.id}>
                                <td>
                                    <span className="item-name">{l.name}</span>
                                    <span className="muted small dishes">
                                        {"for " + ", ".join(l.dishes)}
                                    </span>
                                </td>
                                <td className="r nowrap">{amount(l.qty, l.unit)}</td>
                                <td className="r nowrap">{money(l.cost)}</td>
                            </tr>
                            for l in s.lines
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <th scope="row">
                                {f"Total · {len(s.lines)} item"
                                    + ("" if len(s.lines) == 1 else "s")}
                            </th>
                            <td></td>
                            <td className="r nowrap"><strong>{money(s.total)}</strong></td>
                        </tr>
                    </tfoot>
                </table>
            </div>)}
    </section>;
}
