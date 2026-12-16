impl page -> JsxPage {
    has list_: ShoppingList | None = None;
    has problem: str = "";

    async def load {
        try {
            got: ShoppingList = await shopping_list();
            list_ = got;
            problem = "";
        } except RemoteError as err {
            problem = "Couldn't build the list: " + err.detail;
        }
    }

    async can with entry {
        await load();
    }

    async def flip(line: ShopLine) {
        try {
            await tick(line.id, not line.got);
            await load();
        } except RemoteError as err {
            problem = "Couldn't save that: " + err.detail;
        }
    }

    if list_ is None {
        return <>
            <Notice text={problem} kind="error" />
            {<Loading text="Adding up the week…" /> if problem == "" else None}
        </>;
    }

    left = [l for l in list_.lines if not l.got];

    return <>
        <div className="page-head">
            <div>
                <h1>Shopping list</h1>
                <p className="sub">
                    {f"For {list_.meals} planned meals, with every used recipe expanded and "
                        f"quantities added up."}
                </p>
            </div>
            <div className="row" style={{"flex": "0 0 auto"}}>
                <Link to="/plan" className="button narrow">Week plan</Link>
                <button className="ghost narrow" onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        <Notice text={problem} kind="error" />
        {<div className="card empty">Nothing to buy yet. <Link
                to="/plan"
            >Plan some meals</Link> first.</div>
            if len(list_.lines) == 0
            else <>
                <div className="grid grid-3">
                    <div className="card">
                        <h3>Total cost</h3>
                        <div className="stat">{money(list_.total)}</div>
                    </div>
                    <div className="card">
                        <h3>Ingredients</h3>
                        <div className="stat">{len(list_.lines)}</div>
                    </div>
                    <div className="card">
                        <h3>Still to get</h3>
                        <div className="stat">{len(left)}</div>
                    </div>
                </div>
                <div className="card">
                    <div className="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th />
                                    <th>Ingredient</th>
                                    <th className="num">Quantity</th>
                                    <th className="num">Cost</th>
                                    <th>For</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr key={l.id} style={{"opacity": "0.5" if l.got else "1"}}>
                                        <td style={{"width": "2rem"}}>
                                            <input
                                                type="checkbox"
                                                checked={l.got}
                                                aria-label={"Got " + l.name}
                                                onChange={lambda { flip(l) }}
                                            />
                                        </td>
                                        <td
                                            style={{"textDecoration": "line-through" if l.got else "none"}}
                                        ><strong>{l.name}</strong></td>
                                        <td className="num">{f"{amount(l.qty)} {l.unit}"}</td>
                                        <td className="num">{money(l.cost)}</td>
                                        <td className="muted">{", ".join(l.dishes)}</td>
                                    </tr>
                                    for l in list_.lines
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <td />
                                    <td><strong>Total</strong></td>
                                    <td />
                                    <td className="num"><strong>{money(list_.total)}</strong></td>
                                    <td />
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </>}
    </>;
}
