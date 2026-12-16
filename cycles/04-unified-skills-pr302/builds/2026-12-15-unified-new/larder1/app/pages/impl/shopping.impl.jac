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
            load_error = "Could not build your shopping list: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if data is None {
        return <section className="page">
            <div className="page-head"><h1>Shopping list</h1></div>
            {<Loading label="Adding up your week…" /> if loading else None}
            <Notice message={load_error} onRetry={load} />
        </section>;
    }
    s: ShoppingList = data;
    return <section className="page">
        <div className="page-head row between">
            <div>
                <h1>Shopping list</h1>
                <p
                    className="muted"
                >Everything this week's plan needs, with used recipes expanded and quantities added up per ingredient.</p>
            </div>
            <div className="actions no-print">
                <Link to="/plan" className="btn">← Week plan</Link>
                {<button className="btn" onClick={lambda { window.print(); }}>Print</button>
                    if len(s.lines) > 0
                    else None}
            </div>
        </div>
        <div className="card stats">
            <div className="stat">
                <span className="muted">Meals</span>
                <strong>{s.meals}</strong>
            </div>
            <div className="stat">
                <span className="muted">Ingredients</span>
                <strong>{len(s.lines)}</strong>
            </div>
            <div className="stat">
                <span className="muted">Total cost</span>
                <strong>{money(s.total_cost)}</strong>
            </div>
        </div>
        <Notice message={load_error} onRetry={load} />
        {<div className="card">
            <p className="muted empty">Your week plan is empty. <Link
                    to="/plan"
                >Plan some meals</Link> and they will show up here.</p>
        </div>
            if len(s.lines) == 0
            else <div className="card">
                <div className="table-wrap">
                    <table className="table shopping">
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
                                    <td data-label="Ingredient"><strong>
                                            {l.name}
                                        </strong> <AllergenChips items={l.allergens} /></td>
                                    <td data-label="Quantity" className="num">{qty(l.qty)} {l.unit
                                            + (
                                                "s" if l.unit == "piece" and l.qty != 1 else ""
                                            )}</td>
                                    <td data-label="Cost" className="num">{money(l.cost)}</td>
                                    <td data-label="For" className="muted">
                                        {", ".join(l.used_for)}
                                    </td>
                                </tr>
                                for l in s.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td>Total</td>
                                <td />
                                <td className="num">{money(s.total_cost)}</td>
                                <td />
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>}
    </section>;
}
