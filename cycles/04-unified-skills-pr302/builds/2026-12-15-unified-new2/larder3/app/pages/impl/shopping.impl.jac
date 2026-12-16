impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            data = await shopping_list();
        } except RemoteError as err {
            error = "Couldn't build your shopping list: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    if loading and data is None {
        return <section className="page">
            <Spinner label="Working out what the week needs…" />
        </section>;
    }
    if data is None {
        return <section className="page"><ErrorBox message={error} retry={load} /></section>;
    }
    sl: ShoppingList = data;
    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">
                    Everything your week plan needs, with recipes inside recipes expanded and quantities added up per ingredient.
                </p>
            </div>
            <div className="row-actions">
                <Link to="/plan" className="btn btn-ghost">← Week plan</Link>
                <button
                    className="btn btn-ghost"
                    onClick={lambda { window.print(); }}
                >Print</button>
            </div>
        </div>
        {<ErrorBox message={error} retry={load} /> if error != "" else None}
        {<div className="card">
            <Empty title="Nothing to buy yet.">
                <p className="muted">Add recipes to your <Link
                        to="/plan"
                    >week plan</Link> and the list builds itself.</p>
            </Empty>
        </div>
            if len(sl.items) == 0
            else <div className="card">
                <div className="card-head">
                    <h2>{len(sl.items)} ingredients for {sl.meals} {"meal"
                            if sl.meals == 1
                            else "meals"}</h2>
                </div>
                <div className="table-wrap">
                    <table className="table">
                        <thead>
                            <tr>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Price</th>
                                <th className="num">Cost</th>
                                <th>For</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={it.id}>
                                    <td className="strong">{it.name}</td>
                                    <td className="num nowrap">{qty(
                                            round(it.qty, 2)
                                        )} {it.unit}</td>
                                    <td className="num nowrap muted small">
                                        {unit_price(it.price, it.unit)}
                                    </td>
                                    <td className="num nowrap">{money(it.cost)}</td>
                                    <td className="small muted">{", ".join(it.recipes)}</td>
                                </tr>
                                for it in sl.items
                            ]}
                        </tbody>
                    </table>
                </div>
                <div className="total-line">
                    <span>Total</span>
                    <span data-testid="shopping-total">{money(sl.total)}</span>
                </div>
            </div>}
    </section>;
}
