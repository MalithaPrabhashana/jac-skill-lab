impl amount(qty: float, unit: str) -> str {
    if unit == "piece" {
        return f"{qty:.4g} piece" + ("" if qty == 1 else "s");
    }
    if qty >= 1000 {
        return f"{qty / 1000:.3g} " + ("kg" if unit == "g" else "l");
    }
    return f"{qty:.4g} {unit}";
}

impl page -> JsxPage {
    has shop: Shopping | None = None;
    has loading: bool = True;
    has load_error: str = "";
    has ticked: list[str] = [];

    async def load {
        loading = True;
        load_error = "";
        try {
            shop = await shopping_list();
        } except RemoteError as err {
            load_error = "Couldn't build your shopping list: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    def flip(name: str) {
        ticked = [t for t in ticked if t != name] if name in ticked else ticked + [name];
    }

    if loading {
        return <Loading text="Adding up the week…" />;
    }
    if load_error != "" or shop is None {
        return <ErrorNote text={load_error} on_retry={load} />;
    }
    s: Shopping = shop;
    return <div>
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p>For {s.meals} planned meal{""
                        if s.meals == 1
                        else "s"}, with every used recipe expanded into its ingredients.</p>
            </div>
            <div className="row">
                <Link to="/plan"><button type="button">Edit week plan</button></Link>
                {<button type="button" onClick={lambda { window.print(); }}>Print</button>
                    if len(s.lines) > 0
                    else None}
            </div>
        </div>
        {<div className="card empty">Nothing to buy yet. <Link
                to="/plan"
            >Plan some meals</Link> for the week.</div>
            if len(s.lines) == 0
            else None}
        {<section className="card" aria-label="Items to buy">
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
                            <tr key={l.name} style={{"opacity": 0.5 if l.name in ticked else 1}}>
                                <td style={{"width": "2rem"}}>
                                    <input
                                        type="checkbox"
                                        aria-label={"Got " + l.name}
                                        checked={l.name in ticked}
                                        onChange={lambda { flip(l.name); }}
                                    />
                                </td>
                                <td
                                    style={{"textDecoration": "line-through" if l.name in ticked else "none"}}
                                >{l.name}</td>
                                <td className="num">{amount(l.qty, l.unit)}</td>
                                <td className="num">{money(l.cost)}</td>
                            </tr>
                            for l in s.lines
                        ]}
                        <tr className="total-row">
                            <td></td>
                            <td>Total</td>
                            <td></td>
                            <td className="num">{money(s.total)}</td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </section>
            if len(s.lines) > 0
            else None}
    </div>;
}
