impl amount_text(qty: float, unit: str) -> str {
    if unit == "g" and qty >= 1000 {
        return f"{qty_text(round(qty / 1000, 2))} kg";
    }
    if unit == "ml" and qty >= 1000 {
        return f"{qty_text(round(qty / 1000, 2))} L";
    }
    if unit == "piece" {
        whole = Math.ceil(qty - 0.0001);
        shown = qty_text(round(qty, 2));
        word = "piece" if qty <= 1 else "pieces";
        return f"{shown} {word}" + (f" (buy {whole})" if whole != round(qty, 2) else "");
    }
    return f"{qty_text(round(qty, 1))} {unit}";
}

impl page -> JsxPage {
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has failure: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            got: ShoppingList = await shopping_list();
            shop = got;
        } except RemoteError as err {
            failure = f"Couldn't build your shopping list: {err.detail}";
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if loading {
        return <Spinner label="Adding up your week…" />;
    }
    if failure != "" or shop is None {
        return <ErrorBox message={failure} onRetry={load} />;
    }
    s = shop;

    return <section className="stack">
        <div className="row between wrap">
            <div className="head">
                <h1>Shopping list</h1>
                <p className="muted">
                    {f"{len(s.lines)} ingredient{'' if len(s.lines) == 1 else 's'} for {s.dishes} "
                        f"planned dish{'' if s.dishes == 1 else 'es'}, with every used recipe "
                        f"expanded."}
                </p>
            </div>
            <div className="row no-print">
                <Link to="/plan" className="btn">Week plan</Link>
                {<button className="btn" onClick={lambda { window.print(); }}>🖨 Print</button>
                    if len(s.lines) > 0
                    else None}
            </div>
        </div>
        {<p className="empty">Nothing to buy yet. <Link
                to="/plan"
            >Plan some meals</Link> for the week.</p>
            if len(s.lines) == 0
            else <div className="table-wrap">
                <table className="table">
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
                                <td><b>{l.name}</b></td>
                                <td className="num">{amount_text(l.qty, l.unit)}</td>
                                <td className="num">
                                    {money(l.cost)
                                        if l.price > 0
                                        else <span className="muted">no price</span>}
                                </td>
                                <td className="muted">{", ".join(l.for_dishes)}</td>
                            </tr>
                            for l in s.lines
                        ]}
                    </tbody>
                    <tfoot>
                        <tr><td>Total</td><td /><td className="num">{money(s.total)}</td><td /></tr>
                    </tfoot>
                </table>
            </div>}
        {<p className="muted">No price yet for {", ".join(
                s.unpriced
            )}, so the total leaves them out. Set prices in the <Link
                to="/larder"
            >larder</Link>.</p>
            if len(s.unpriced) > 0
            else None}
    </section>;
}
