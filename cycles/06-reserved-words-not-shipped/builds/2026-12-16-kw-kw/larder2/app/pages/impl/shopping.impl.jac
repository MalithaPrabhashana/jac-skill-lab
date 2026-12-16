impl page -> JsxPage {
    has data: ShoppingList | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has got: list[str] = [];

    async def load {
        loading = True;
        try {
            data = await shopping_list();
            load_error = "";
        } except RemoteError as err {
            load_error = error_text(err, "make your shopping list");
        }
        loading = False;
    }

    async can with entry {
        kept: any = localStorage.getItem("larder-got");
        if kept is not None and kept is not JsNull and kept != "" {
            got = str(kept).split("|");
        }
        await load();
    }

    def tick(line_id: str, on: bool) {
        now = [g for g in got if g != line_id] + ([line_id] if on else []);
        got = now;
        localStorage.setItem("larder-got", "|".join(now));
    }

    def untick_all {
        got = [];
        localStorage.setItem("larder-got", "");
    }

    s = data;
    if s is None {
        if loading {
            return <Loading text="Adding up your week…" />;
        }
        return <Notice
            kind="error"
            text={load_error if load_error != "" else "Couldn't make your shopping list."}
            retry={load}
        />;
    }
    left = len([l for l in s.lines if l.id not in got]);

    return <div className="stack">
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p
                >Everything your week plan needs, with sauces, doughs and other used recipes broken down to ingredients.</p>
            </div>
            <div className="row no-print">
                <button type="button" className="secondary" onClick={load} disabled={loading}>
                    {"Refreshing…" if loading else "Refresh"}
                </button>
                <button
                    type="button"
                    className="secondary"
                    onClick={lambda { window.print(); }}
                >Print</button>
            </div>
        </div>
        <Notice kind="error" text={load_error} retry={load} />
        {<div className="card empty">Nothing planned this week. <Link
                to="/plan"
            >Plan some meals</Link> and your list appears here.</div>
            if len(s.lines) == 0
            else <div className="stack">
                <section className="card stats" aria-label="Totals">
                    <div className="stat">
                        <span className="value">{money(s.total)}</span>
                        <span className="label">total cost</span>
                    </div>
                    <div className="stat">
                        <span className="value">{len(s.lines)}</span>
                        <span className="label">ingredients</span>
                    </div>
                    <div className="stat">
                        <span className="value">{s.dishes}</span>
                        <span className="label">dishes planned</span>
                    </div>
                    <div className="stat">
                        <span className="value">{left}</span>
                        <span className="label">still to buy</span>
                    </div>
                </section>
                {<Notice
                    kind="info"
                    text={f"{s.unpriced} ingredient{'' if s.unpriced == 1 else 's'} have no price yet, so the total leaves them out. Add prices on the Larder page."}
                />
                    if s.unpriced > 0
                    else None}
                <section className="card" aria-label="Ingredients to buy">
                    <div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th><span className="sr-only">Got it</span></th>
                                    <th>Ingredient</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr
                                        key={l.id}
                                        style={{"opacity": "0.5" if l.id in got else "1"}}
                                    >
                                        <td style={{"width": "2.5rem"}}>
                                            <input
                                                type="checkbox"
                                                className="tick"
                                                aria-label={"Got " + l.name}
                                                checked={l.id in got}
                                                onChange={lambda (e: any) { tick(l.id, e.target.checked); }}
                                                style={{"width": "1.15rem", "minHeight": "0", "height": "1.15rem", "accentColor": "var(--accent)"}}
                                            />
                                        </td>
                                        <td>
                                            <strong
                                                style={{"textDecoration": "line-through" if l.id in got else "none"}}
                                            >{l.name}</strong>
                                            <div className="small muted">for {", ".join(
                                                    l.dishes
                                                )}</div>
                                        </td>
                                        <td className="num">{measure(l.qty, l.unit)}</td>
                                        <td className="num">
                                            {money(l.cost)
                                                if l.priced
                                                else <span className="muted">no price</span>}
                                        </td>
                                    </tr>
                                    for l in s.lines
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td />
                                    <td><strong>Total</strong></td>
                                    <td />
                                    <td className="num"><strong>{money(s.total)}</strong></td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </section>
                {<div className="row no-print">
                    <button
                        type="button"
                        className="ghost"
                        onClick={untick_all}
                    >Untick everything</button>
                </div>
                    if len(got) > 0
                    else None}
            </div>}
    </div>;
}
