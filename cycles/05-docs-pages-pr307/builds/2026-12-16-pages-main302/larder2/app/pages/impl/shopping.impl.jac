impl page -> JsxPage {
    has list_: ShoppingList | None = None;
    has loading: bool = True;
    has problem: str = "";

    async def load {
        loading = True;
        problem = "";
        try {
            list_ = await shopping_list();
        } except RemoteError as err {
            problem = "Couldn't make your shopping list: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if list_ is None {
        return <section className="page">
            <h1>Shopping list</h1>
            {<Spinner label="Adding up your week…" /> if loading else None}
            {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
        </section>;
    }
    shop: ShoppingList = list_;
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">
                    {f"Everything the {shop.planned} planned "
                        f"{'dish' if shop.planned == 1 else 'dishes'} need, with the recipes "
                        f"inside them expanded."
                        if shop.planned > 0
                        else "Nothing is planned this week yet."}
                </p>
            </div>
            <div className="actions no-print">
                <Link to="/plan" className="btn">Edit week plan</Link>
                {<button
                    type="button"
                    className="btn btn-ghost"
                    onClick={lambda { window.print(); }}
                >Print</button>
                    if len(shop.lines) > 0
                    else None}
            </div>
        </div>
        {<ErrorBox message={problem} retry={load} /> if problem != "" else None}
        {<div className="card empty">Plan some recipes on the <Link
                to="/plan"
            >week plan</Link> and their ingredients will be listed here.</div>
            if len(shop.lines) == 0
            else <div className="card">
                <table className="shop">
                    <thead>
                        <tr>
                            <th scope="col">Ingredient</th>
                            <th scope="col" className="num">Quantity</th>
                            <th scope="col" className="num">Cost</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr key={l.id}>
                                <td>
                                    <span className="shop-name">{l.name}</span>
                                    {<span className="chips inline">
                                        {[
                                            <span key={a} className="chip">{a}</span>
                                            for a in l.allergens
                                        ]}
                                    </span>
                                        if len(l.allergens) > 0
                                        else None}
                                </td>
                                <td className="num">{quantity(l.qty, l.unit)}</td>
                                <td className="num">{money(l.cost)}</td>
                            </tr>
                            for l in shop.lines
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <th scope="row">Total</th>
                            <td></td>
                            <td className="num total">{money(shop.total)}</td>
                        </tr>
                    </tfoot>
                </table>
            </div>}
    </section>;
}
