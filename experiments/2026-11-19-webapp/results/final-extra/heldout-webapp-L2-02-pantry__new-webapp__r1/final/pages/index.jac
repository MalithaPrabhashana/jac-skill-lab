import from pantry { Item, AddItem, ListItems, UseItem }

def:pub Page -> JsxPage {
    has items: list[Item] = [],
        name: str = "",
        qty: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = res.reports;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        nm = name.strip();
        if nm == "" {
            error = "Name is required";
            return;
        }
        qtyStr = qty.strip();
        if not qtyStr.isdigit() or int(qtyStr) < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        root spawn AddItem(name=nm, qty=int(qtyStr));
        name = "";
        qty = "";
        await load();
    }

    async def useOne(id: str) {
        root spawn UseItem(item_id=id, qty=1);
        await load();
    }

    <div>
        <form onSubmit={add}>
            <input placeholder="Item name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input type="number" placeholder="Quantity" value={qty}
                onChange={lambda (e: ChangeEvent) { qty = e.target.value; }}/>
            <button type="submit">Add</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={jid(it)}>
                    <span>{it.name} x{it.qty}</span>
                    <button onClick={lambda { useOne(jid(it)); }}>Use one</button>
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
