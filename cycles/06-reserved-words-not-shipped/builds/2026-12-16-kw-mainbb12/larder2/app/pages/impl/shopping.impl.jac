impl page -> JsxPage {
    has list_: ShoppingList | None = None;
    has loading: bool = True;
    has error: str = "";
    has got: list[str] = [];

    async def load {
        loading = True;
        error = "";
        try {
            list_ = await shopping_list();
        } except RemoteError as e {
            error = "Couldn't make your shopping list: " + e.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def tick(id: str) {
        got = [g for g in got if g != id] if id in got else got + [id];
    }

    return <section>
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p>Everything the week plan needs, with used recipes broken down to ingredients.</p>
            </div>
            <div className="row no-print">
                <Link to="/plan"><button tabIndex={-1}>Week plan</button></Link>
                <button onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        <ErrorNote message={error} onRetry={load} />
        {<Loading /> if loading else None}
        {<div className="card">
            {<p className="empty">Nothing planned yet. <Link
                    to="/plan"
                >Put recipes on the week</Link> and the list appears here.</p>
                if len(list_.lines) == 0
                else <div>
                    <div className="spread" style={{"marginBottom": "0.5rem"}}>
                        <span className="muted">
                            {f"{len(list_.lines)} ingredient(s) for {list_.meals} planned meal(s)"}
                        </span>
                        <span>
                            <span className="muted small">Total </span>
                            <span className="big">{money(list_.total)}</span>
                        </span>
                    </div>
                    <div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th style={{"width": "2rem"}} className="no-print" />
                                    <th>Ingredient</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th className="hide-sm">For</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr
                                        key={l.ingredient_id}
                                        style={{"opacity": "0.5" if l.ingredient_id in got else "1"}}
                                    >
                                        <td className="no-print">
                                            <input
                                                type="checkbox"
                                                aria-label={"Got " + l.name}
                                                checked={l.ingredient_id in got}
                                                onChange={lambda { tick(l.ingredient_id); }}
                                            />
                                        </td>
                                        <td
                                            style={{"textDecoration": "line-through" if l.ingredient_id in got else "none"}}
                                        ><strong>{l.name}</strong></td>
                                        <td className="num">{qty(l.qty)} {l.unit}</td>
                                        <td className="num">{money(l.cost)}</td>
                                        <td className="hide-sm small muted">
                                            {", ".join(l.dishes)}
                                        </td>
                                    </tr>
                                    for l in list_.lines
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td className="no-print" />
                                    <td><strong>Total</strong></td>
                                    <td />
                                    <td className="num"><strong>{money(list_.total)}</strong></td>
                                    <td className="hide-sm" />
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>}
        </div>
            if list_ is not None and not loading
            else None}
    </section>;
}
