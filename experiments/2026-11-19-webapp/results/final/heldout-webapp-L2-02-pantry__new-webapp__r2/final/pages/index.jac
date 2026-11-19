import from pantry { Item, AddItem, ListItems, UseItem }

def:pub HomePage -> JsxPage {
    has items: list[Item] = [],
        name: str = "",
        qty: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = res.reports;
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        nm = name.strip();
        if nm == "" {
            error = "Name is required";
            return;
        }
        if not qty.strip().isdigit() or int(qty.strip()) < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        root spawn AddItem(name=nm, qty=int(qty.strip()));
        name = "";
        qty = "";
        await load();
    }

    async def useOne(id: str) {
        root spawn UseItem(item_id=id, qty=1);
        await load();
    }

    <div>
        <form onSubmit={submit}>
            <input placeholder="Item name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Quantity" type="number" value={qty}
                onChange={lambda (e: ChangeEvent) { qty = e.target.value; }}/>
            <button type="submit">Add</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(it)}>
                    {it.name} x{it.qty}
                    <button onClick={lambda { useOne(jid(it)); }}>Use one</button>
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
