impl page -> JsxPage {
    has found: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";
    has ticked: list[str] = [];

    async def load {
        loading = True;
        problem = "";
        try {
            got: ShoppingList = await shopping_list();
            found = got;
        } except RemoteError as err {
            problem = "Couldn't build your shopping list: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        kept = localStorage.getItem("larder-ticked");
        if kept is not None and kept is not JsNull and kept != "" {
            ticked = kept.split(",");
        }
        await load();
    }

    def tick(id: str) {
        now = [x for x in ticked if x != id] if id in ticked else ticked + [id];
        localStorage.setItem("larder-ticked", ",".join(now));
        ticked = now;
    }

    items = found.items if found is not None else [];
    total = found.total if found is not None else 0.0;
    planned = found.planned if found is not None else 0;

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">
                    Everything the week's {planned} planned dish{""
                        if planned == 1
                        else "es"} need, with used recipes expanded.
                </p>
            </div>
            <div className="row tight">
                <button className="secondary" onClick={load} disabled={loading}>Refresh</button>
                <button className="secondary" onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        <Problem text={problem} retry={load} />
        {<Spinner label="Adding up your week…" /> if loading else None}
        {<div className="card">
            <p className="empty">Nothing to buy yet. <Link
                    to="/plan"
                >Plan some meals</Link> first.</p>
        </div>
            if not loading and problem == "" and len(items) == 0
            else None}
        {<div className="card">
            <div className="table-wrap">
                <table className="shopping">
                    <thead>
                        <tr>
                            <th></th>
                            <th>Ingredient</th>
                            <th className="num">Quantity</th>
                            <th className="num">Cost</th>
                            <th>For</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={i.id} className={"done" if i.id in ticked else ""}>
                                <td>
                                    <input
                                        type="checkbox"
                                        aria-label={"Got " + i.name}
                                        checked={i.id in ticked}
                                        onChange={lambda { tick(i.id); }}
                                    />
                                </td>
                                <td><strong>{i.name}</strong></td>
                                <td className="num">{amount(i.quantity)} {i.unit}</td>
                                <td className="num">{money(i.cost)}</td>
                                <td className="muted small">{", ".join(i.dishes)}</td>
                            </tr>
                            for i in items
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <td></td>
                            <td>Total</td>
                            <td></td>
                            <td className="num total">{money(total)}</td>
                            <td></td>
                        </tr>
                    </tfoot>
                </table>
            </div>
        </div>
            if len(items) > 0
            else None}
    </section>;
}
