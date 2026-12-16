impl page -> JsxPage {
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            got: ShoppingList = await shopping_list();
            shop = got;
        } except RemoteError as err {
            problem = f"Couldn't build the shopping list: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <div>
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p
                    className="sub"
                >Everything this week's plan needs, with the recipes inside recipes expanded and quantities added up.</p>
            </div>
            <div className="row no-print">
                <Link to="/plan" className="btn">Week plan</Link>
                {<button onClick={lambda { window.print(); }}>Print</button>
                    if shop is not None and len(shop.lines) > 0
                    else None}
            </div>
        </div>
        <Problem message={problem} onRetry={load} />
        {<Loading text="Adding up the week…" /> if loading and shop is None else None}
        {<section className="card">
            {<p className="empty">Nothing to buy yet. <Link
                    to="/plan"
                >Put some recipes on your week plan</Link>.</p>
                if len(shop.lines) == 0
                else None}
            {<div>
                <div className="spread" style={{"marginBottom": "0.5rem"}}>
                    <span className="muted">{len(shop.lines)} ingredient{""
                            if len(shop.lines) == 1
                            else "s"} for {shop.meals} planned meal{""
                            if shop.meals == 1
                            else "s"}</span>
                    <span>Total <span className="big" style={{"marginLeft": "0.4rem"}}>
                            {money(shop.total)}
                        </span></span>
                </div>
                <div className="table-wrap">
                    <table className="list">
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                                <th>For</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={l.id}>
                                    <td><strong>{l.name}</strong></td>
                                    <td className="num">{amount(
                                            round(l.qty, 1)
                                                if l.unit != "piece"
                                                else round(l.qty, 2),
                                        )} {l.unit}</td>
                                    <td className="num">{money(l.cost)}</td>
                                    <td className="muted" style={{"fontSize": "0.85rem"}}>
                                        {", ".join(l.recipes)}
                                    </td>
                                </tr>
                                for l in shop.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td><strong>Total</strong></td>
                                <td />
                                <td className="num"><strong>{money(shop.total)}</strong></td>
                                <td />
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>
                if len(shop.lines) > 0
                else None}
        </section>
            if shop is not None
            else None}
    </div>;
}
