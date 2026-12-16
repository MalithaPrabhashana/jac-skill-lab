impl page -> JsxPage {
    has data: ShoppingList = ShoppingList(lines=[], total=0.0, meals=0);
    has loading: bool = True;
    has error: str = "";

    async def load {
        loading = True;
        error = "";
        try {
            data = await shopping_list();
        } except RemoteError as err {
            error = "Couldn't build your shopping list: " + err.detail;
        }
        loading = False;
    }

    async can with entry {
        await load();
    }

    return <div class="page">
        <div class="page-head row between">
            <div>
                <h1>Shopping list</h1>
                <p
                    class="muted"
                >Everything this week's plan needs, with used recipes such as sauces and doughs expanded and quantities added up.</p>
            </div>
            <div class="row center">
                <Link to="/plan" class="btn">Week plan</Link>
                <button class="btn ghost" onClick={lambda { window.print(); }}>Print</button>
            </div>
        </div>
        {<ErrorNote message={error} onRetry={load} /> if error != "" else None}
        {<Spinner label="Adding up your week" /> if loading else None}
        {<section class="card">
            <p class="empty">Your week plan is empty. <Link
                    to="/plan"
                >Plan some meals</Link> to build a list.</p>
        </section>
            if not loading and error == "" and data.meals == 0
            else None}
        {<section class="card">
            <div class="stats" style="margin-bottom: 1rem">
                <div class="stat">
                    <div class="label">Meals</div>
                    <div class="value">{data.meals}</div>
                </div>
                <div class="stat">
                    <div class="label">Ingredients</div>
                    <div class="value">{len(data.lines)}</div>
                </div>
                <div class="stat">
                    <div class="label">Total cost</div>
                    <div class="value" data-test="shop-total">{money(data.total)}</div>
                </div>
            </div>
            <div class="table-wrap">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th class="num">Quantity</th>
                            <th class="num">Cost</th>
                            <th>For</th>
                        </tr>
                    </thead>
                    <tbody>
                        {[
                            <tr>
                                <td class="title">{x.name}</td>
                                <td class="num">{qty_text(x.qty)} {x.unit}{(
                                        " · buy " + str(int(x.qty) + 1)
                                    )
                                        if x.unit == "piece" and x.qty > int(x.qty)
                                        else ""}</td>
                                <td class="num">{money(x.cost)}</td>
                                <td class="small muted">{", ".join(x.dishes)}</td>
                            </tr>
                            for x in data.lines
                        ]}
                    </tbody>
                    <tfoot>
                        <tr>
                            <td>Total</td>
                            <td></td>
                            <td class="num">{money(data.total)}</td>
                            <td></td>
                        </tr>
                    </tfoot>
                </table>
            </div>
        </section>
            if data.meals > 0
            else None}
    </div>;
}
