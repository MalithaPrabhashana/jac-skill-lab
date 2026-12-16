impl page -> JsxPage {
    has shop: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has copied: bool = False;

    async def load {
        loading = True;
        load_error = "";
        try {
            shop = await shopping_list();
        } except RemoteError as problem {
            load_error = "Couldn't build your shopping list: " + problem.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def copy_list {
        if shop is None {
            return;
        }
        text = "\n".join([l.name + " — " + amount(l.qty, l.unit) for l in shop.lines]);
        try {
            await navigator.clipboard.writeText(text);
            copied = True;
        } except Exception {
            copied = False;
        }
    }

    if shop is None {
        return <div className="page">
            <header className="page-head"><div><h1>Shopping list</h1></div></header>
            <ErrorNote message={load_error} onRetry={load} />
            {<Spinner label="Adding up your week…" /> if loading else None}
        </div>;
    }

    s: ShoppingList = shop;

    return <div className="page">
        <header className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">For {s.meals} planned {"meal"
                        if s.meals == 1
                        else "meals"}, with every used recipe expanded down to its ingredients.</p>
            </div>
            <div className="actions">
                <Link to="/plan" className="btn">Edit the week</Link>
                {<button type="button" className="btn btn-ghost" onClick={copy_list}>
                    {"Copied ✓" if copied else "Copy list"}
                </button>
                    if len(s.lines) > 0
                    else None}
            </div>
        </header>
        <ErrorNote message={load_error} onRetry={load} />
        {<div className="card">
            <EmptyState title="Nothing to buy yet.">
                <p className="muted">Put recipes on your <Link
                        to="/plan"
                    >week plan</Link> and their ingredients appear here.</p>
            </EmptyState>
        </div>
            if len(s.lines) == 0
            else <div className="split split-wide">
                <section className="card" aria-label="Ingredients to buy">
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
                                    <tr key={l.id}>
                                        <td><strong>{l.name}</strong></td>
                                        <td className="num">{amount(l.qty, l.unit)}</td>
                                        <td className="num">{money(l.cost)}</td>
                                        <td className="muted small">{", ".join(l.recipes)}</td>
                                    </tr>
                                    for l in s.lines
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td>Total</td>
                                    <td></td>
                                    <td className="num">{money(s.total)}</td>
                                    <td></td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </section>
                <section className="card stack" aria-label="Week total">
                    <div className="total-row">
                        <span className="muted">Week total</span>
                        <span className="total-big">{money(s.total)}</span>
                    </div>
                    <p className="muted small">{len(s.lines)} {"ingredient"
                            if len(s.lines) == 1
                            else "ingredients"} across {s.meals} {"meal"
                            if s.meals == 1
                            else "meals"}. Prices come from your larder.</p>
                </section>
            </div>}
    </div>;
}
