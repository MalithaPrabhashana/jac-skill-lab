impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            got: ShoppingList = await shopping_list();
            data = got;
        } except RemoteError as err {
            load_error = f"Couldn't build your shopping list: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if loading {
        return <Spinner label="Adding up the week…" />;
    }
    if load_error != "" or data is None {
        return <ErrorBox message={load_error} onRetry={load} />;
    }
    d = data;
    return <section className="page">
        <div className="row between wrap">
            <div className="page-head">
                <h1>Shopping list</h1>
                <p className="muted">Everything this week's {d.meals} planned meal{""
                        if d.meals == 1
                        else "s"} need{"s"
                        if d.meals == 1
                        else ""}, with sauces and doughs broken down into their ingredients.</p>
            </div>
            <div className="stats">
                <div className="stat">
                    <span className="muted small">Items</span>
                    <span className="stat-value">{len(d.lines)}</span>
                </div>
                <div className="stat">
                    <span className="muted small">Total cost</span>
                    <span className="stat-value">{money(d.total)}</span>
                </div>
                <button
                    className="btn"
                    style={{"alignSelf": "center"}}
                    onClick={lambda { window.print(); }}
                >Print</button>
            </div>
        </div>
        {<div className="card">
            <p className="empty">Nothing to buy yet. <Link
                    to="/plan"
                >Plan some meals</Link> first.</p>
        </div>
            if len(d.lines) == 0
            else <div className="card table-wrap">
                <table className="table">
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th className="num">Quantity</th>
                            <th>Unit</th>
                            <th className="num">Cost</th>
                            <th>For</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={l.id}>
                                <td className="strong">{l.name}</td>
                                <td className="num">{amount(round(l.quantity, 2))}</td>
                                <td>{l.unit}</td>
                                <td className="num">{money(l.cost)}</td>
                                <td className="muted small">{", ".join(l.dishes)}</td>
                            </tr>
                            for l in d.lines
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <td>Total</td>
                            <td></td>
                            <td></td>
                            <td className="num">{money(d.total)}</td>
                            <td></td>
                        </tr>
                    </tfoot>
                </table>
            </div>}
    </section>;
}
