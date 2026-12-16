impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";

    async def load {
        loading = True;
        load_error = "";
        try {
            data = await shopping_list();
        } except RemoteError as err {
            load_error = f"Couldn't build your shopping list: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <>
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p
                >Everything this week's plan needs, with recipes inside recipes worked out and added up.</p>
            </div>
            <div className="row no-print">
                <Link to="/week" className="button ghost">Edit week plan</Link>
                {<button className="ghost" onClick={lambda { window.print(); }}>Print</button>
                    if data is not None and len(data.lines) > 0
                    else None}
            </div>
        </div>
        <ErrorNote message={load_error} onRetry={load} />
        {<Loading label="Adding up your week…" /> if loading and data is None else None}
        {<section className="card stack">
            {<p className="empty">Your week plan is empty. <Link
                    to="/week"
                >Plan some meals</Link> and the list fills itself in.</p>
                if data.meals == 0
                else None}
            {<>
                <div className="spread">
                    <span className="muted">{len(data.lines)} {"item"
                            if len(data.lines) == 1
                            else "items"} for {data.meals} {"meal"
                            if data.meals == 1
                            else "meals"}</span>
                    <span>
                        <span className="stat-label">Total </span>
                        <span className="big-number">{money(data.total)}</span>
                    </span>
                </div>
                <div className="table-wrap">
                    <table>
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
                                <tr key={l.ingredient_id}>
                                    <td><strong>{l.name}</strong></td>
                                    <td className="num">{amount(l.qty)} {l.unit}{<div
                                            className="muted small-text"
                                        >buy {Math.ceil(l.qty)}</div>
                                            if l.unit == "piece" and l.qty != Math.ceil(l.qty)
                                            else None}</td>
                                    <td className="num">{money(l.cost)}</td>
                                    <td className="small-text muted">{", ".join(l.dishes)}</td>
                                </tr>
                                for l in data.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td><strong>Total</strong></td>
                                <td></td>
                                <td className="num"><strong>{money(data.total)}</strong></td>
                                <td></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </>
                if data.meals > 0
                else None}
        </section>
            if data is not None
            else None}
    </>;
}
