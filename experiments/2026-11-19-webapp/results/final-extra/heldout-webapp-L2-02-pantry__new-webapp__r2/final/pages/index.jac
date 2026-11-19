import from pantry { Item, AddItem, ListItems, UseItem }

def:pub IndexPage -> JsxPage {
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
        trimmed = name.strip();
        if trimmed == "" {
            error = "Name is required";
            return;
        }
        if not qty.strip().isdigit() {
            error = "Quantity must be at least 1";
            return;
        }
        q: int = int(qty.strip());
        if q < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        await (root spawn AddItem(name=trimmed, qty=q));
        name = "";
        qty = "";
        await load();
    }

    async def useOne(item_id: str) {
        await (root spawn UseItem(item_id=item_id, qty=1));
        await load();
    }

    <div>
        <form onSubmit={add}>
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
                    <span>{f"{it.name} x{it.qty}"}</span>
                    <button onClick={lambda { useOne(jid(it)); }}>Use one</button>
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
