import from expenses.store { Expense, AddExpense, ListExpenses, category_totals, delete_expense }

def:pub Expenses -> JsxElement {
    has items: list[Expense] = [],
        totals: dict[str, int] = {},
        amount: str = "",
        category: str = "",
        note: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        res = root spawn ListExpenses();
        items = res.reports;
        totals = await category_totals();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not amount.strip().isdigit() {
            error = "Invalid expense";
            return;
        }
        n = int(amount.strip());
        res = root spawn AddExpense(amount=n, category=category, note=note);
        if len(res.reports) == 0 {
            error = "Invalid expense";
            return;
        }
        error = "";
        amount = "";
        category = "";
        note = "";
        await load();
    }

    async def remove(id: str) {
        await delete_expense(id);
        await load();
    }

    total = 0;
    for x in items { total = total + x.amount; }
    <div>
        <form onSubmit={add}>
            <input placeholder="Amount" value={amount}
                onChange={lambda (e: ChangeEvent) { amount = e.target.value; }}/>
            <input placeholder="Category" value={category}
                onChange={lambda (e: ChangeEvent) { category = e.target.value; }}/>
            <input placeholder="Note" value={note}
                onChange={lambda (e: ChangeEvent) { note = e.target.value; }}/>
            <button type="submit">Add expense</button>
        </form>
        {error and <p>{error}</p>}
        <p>Total: {total}</p>
        <ul>
            {[<li key={k}>{k}: {totals[k]}</li> for k in Object.keys(totals)]}
        </ul>
        <ul>
            {[
                <li key={jid(x)}>
                    {x.amount} {x.category} {x.note}
                    <button onClick={lambda { remove(jid(x)); }}>Delete</button>
                </li>
                for x in items
            ]}
        </ul>
    </div>
}
