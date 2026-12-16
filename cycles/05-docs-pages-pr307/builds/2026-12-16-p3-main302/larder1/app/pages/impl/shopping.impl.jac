impl page -> JsxPage {
    has list_: ShoppingList | None = None;
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            list_ = await shopping_list();
        } except RemoteError as e {
            error = e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    lines = list_.lines if list_ is not None else [];

    return <div className="page">
        <div className="page-head">
            <div className="row between">
                <h1>Shopping list</h1>
                <div className="actions">
                    <Link to="/week" className="btn ghost small">← Week plan</Link>
                    {<button
                        className="btn small"
                        onClick={lambda { window.print(); }}
                    >Print</button>
                        if len(lines) > 0
                        else None}
                </div>
            </div>
            <p className="muted">
                {f"For {list_.meals} planned meal(s): {len(lines)} ingredient(s), "
                    f"{money(list_.total_cost)} in all."
                    if list_ is not None
                    else "Everything this week's plan needs."}
            </p>
        </div>
        {<Spinner /> if loading and list_ is None else None}
        <ErrorBox message={error} onRetry={load} />
        {<Empty>Nothing to buy yet. <Link
                to="/week"
            >Plan some meals</Link> and their ingredients show up here.</Empty>
            if list_ is not None and len(lines) == 0
            else None}
        {<section className="card">
            <table className="t">
                <thead>
                    <tr>
                        <th>Ingredient</th>
                        <th className="n">Quantity</th>
                        <th className="n">Cost</th>
                        <th>For</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={l.ingredient_id}>
                            <td><strong>{l.name}</strong></td>
                            <td className="n">{amount_text(l.quantity, l.unit)}</td>
                            <td className="n">{money(l.cost)}</td>
                            <td className="muted small">{", ".join(l.dishes)}</td>
                        </tr>
                        for l in lines
                    ]}
                </tbody>
                <tfoot>
                    <tr>
                        <td>Total</td>
                        <td />
                        <td className="n">{money(list_.total_cost)}</td>
                        <td />
                    </tr>
                </tfoot>
            </table>
        </section>
            if list_ is not None and len(lines) > 0
            else None}
    </div>;
}
