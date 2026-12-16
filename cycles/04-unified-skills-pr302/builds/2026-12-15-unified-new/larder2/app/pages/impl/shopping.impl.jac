impl page -> JsxPage {
    has list_now: ShoppingList | None = None;
    has loading: bool = True;
    has failure: str = "";

    async def load {
        loading = True;
        failure = "";
        try {
            list_now = await shopping_list();
        } except RemoteError as err {
            failure = "Couldn't build your shopping list: " + str(err.detail);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def buy(it: ShopItem) -> str {
        if it.unit == "piece" {
            whole = int(it.qty);
            if float(whole) < it.qty - 0.001 {
                whole = whole + 1;
            }
            return f"{amount(round(it.qty, 2))} piece"
                + ("" if it.qty == 1.0 else "s")
                + (f" (buy {whole})" if float(whole) != round(it.qty, 2) else "");
        }
        return f"{amount(round(it.qty, 1))} {it.unit}";
    }

    return <section className="page">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p
                    className="muted"
                >Everything this week's plan needs. Recipes used inside recipes are broken down to their ingredients.</p>
            </div>
            <div className="row no-print">
                <button
                    type="button"
                    className="btn"
                    onClick={lambda { window.print(); }}
                >Print</button>
                <Link to="/plan" className="btn ghost">← Week plan</Link>
            </div>
        </div>
        {<Spinner label="Adding up your week…" />
            if loading
            else (
                <ErrorNote message={failure} onRetry={load} />
                    if failure != "" or list_now is None
                    else <div className="card">
                        {<div className="empty">
                            <p>Your week plan is empty, so there's nothing to buy.</p>
                            <Link to="/plan" className="btn primary">Plan your week</Link>
                        </div>
                            if list_now.meals == 0
                            else <div>
                                <div className="stats">
                                    <div className="stat">
                                        <div className="label">Meals</div>
                                        <div className="value">{list_now.meals}</div>
                                    </div>
                                    <div className="stat">
                                        <div className="label">Ingredients</div>
                                        <div className="value">{len(list_now.items)}</div>
                                    </div>
                                    <div className="stat">
                                        <div className="label">Total cost</div>
                                        <div className="value">{money(list_now.total)}</div>
                                    </div>
                                </div>
                                <div className="table-wrap">
                                    <table className="table">
                                        <thead>
                                            <tr>
                                                <th>Ingredient</th>
                                                <th>Quantity</th>
                                                <th>For</th>
                                                <th>Cost</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {[
                                                <tr key={it.id}>
                                                    <td className="strong">{it.name}</td>
                                                    <td className="num">{buy(it)}</td>
                                                    <td className="muted small">
                                                        {", ".join(it.recipes)}
                                                    </td>
                                                    <td className="num">{money(it.cost)}</td>
                                                </tr>
                                                for it in list_now.items
                                            ]}
                                        </tbody>
                                        <tfoot>
                                            <tr>
                                                <td>Total</td>
                                                <td></td>
                                                <td></td>
                                                <td className="num">{money(list_now.total)}</td>
                                            </tr>
                                        </tfoot>
                                    </table>
                                </div>
                            </div>}
                    </div>
            )}
    </section>;
}
