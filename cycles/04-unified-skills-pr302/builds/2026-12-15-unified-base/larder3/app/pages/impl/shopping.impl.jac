impl page -> JsxPage {
    has list_: ShoppingList | None = None;
    has loading: bool = True;
    has error: str = "";
    has saving: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            list_ = await shopping_list();
        } except RemoteError as e {
            error = problem(e);
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    async def tick(l: ShoppingLine) {
        saving = l.id;
        try {
            list_ = await mark_got(l.id, not l.got);
        } except RemoteError as e {
            error = problem(e);
        }
        saving = "";
    }

    if list_ is None {
        return <div className="stack-lg">
            <h1>Shopping list</h1>
            {<Spinner label="Adding up the week…" /> if loading else None}
            <ErrorBox message={error} onRetry={load} />
        </div>;
    }
    s: ShoppingList = list_;

    return <div className="stack-lg">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="muted">Everything this week's {s.meals} meal{(
                        "" if s.meals == 1 else "s"
                    )} need, with the recipes they use opened up and the quantities added together.</p>
            </div>
            <div className="row no-print">
                <Link to="/plan" className="btn ghost">← Week plan</Link>
                <button className="btn" onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        <ErrorBox message={error} onRetry={load} />
        {<p className="card empty">Nothing to buy yet. <Link
                to="/plan"
            >Plan some meals</Link> first.</p>
            if len(s.lines) == 0
            else <section className="card">
                <div className="table-wrap">
                    <table className="table shopping">
                        <thead>
                            <tr>
                                <th></th>
                                <th>Ingredient</th>
                                <th className="num">Quantity</th>
                                <th className="num">Cost</th>
                            </tr>
                        </thead>
                        <tbody>
                            {[
                                <tr key={l.id} className={("done" if l.got else "")}>
                                    <td style={{"width": "2rem"}}>
                                        <input
                                            type="checkbox"
                                            aria-label={"Got " + l.name}
                                            checked={l.got}
                                            disabled={saving == l.id}
                                            onChange={lambda { tick(l) }}
                                        />
                                    </td>
                                    <td className="strong">{l.name}</td>
                                    <td className="num">{qty_text(l.qty)} {l.unit}</td>
                                    <td className="num">{money(l.cost)}</td>
                                </tr>
                                for l in s.lines
                            ]}
                        </tbody>
                        <tfoot>
                            <tr>
                                <td></td>
                                <td>Total</td>
                                <td></td>
                                <td className="num total">{money(s.total)}</td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </section>}
    </div>;
}
