impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            data = await shopping_list();
        } except RemoteError as err {
            problem = err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <section>
        <div className="row between">
            <h1>Shopping list</h1>
            <div className="row no-print">
                <Link to="/plan">Week plan</Link>
                <button className="ghost" onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        <ErrorBox message={problem} onRetry={load} />
        {<Spinner /> if loading else None}
        {<p className="muted">Your week plan is empty. <Link
                to="/plan"
            >Put some recipes on days</Link> and the list appears here.</p>
            if data is not None and data.planned == 0
            else None}
        {<div className="card">
            <p className="muted small">
                {"For "
                    + plural(data.planned, "planned dish")
                    + ", with every used recipe expanded into its ingredients."}
            </p>
            <table>
                <thead>
                    <tr>
                        <th>Ingredient</th>
                        <th className="num">Quantity</th>
                        <th className="num">Cost</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={l.id}>
                            <td>
                                <strong>{l.name}</strong>
                                <div className="muted small">
                                    {"for " + ", ".join(l.for_recipes)}
                                </div>
                            </td>
                            <td className="num">{qty_text(l.qty) + " " + l.unit}</td>
                            <td className="num">{money(l.cost)}</td>
                        </tr>
                        for l in data.lines
                    ]}
                </tbody>
                <tfoot>
                    <tr><td>Total</td><td /><td className="num">{money(data.total)}</td></tr>
                </tfoot>
            </table>
        </div>
            if data is not None and data.planned > 0
            else None}
    </section>;
}
