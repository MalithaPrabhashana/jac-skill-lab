import from pantry { Item, AddItem, ListItems, UseItem }

def:pub PantryPage -> JsxPage {
    has items: list[Item] = [],
        name: str = "",
        qty: str = "1",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        result = root spawn ListItems();
        items = result.reports;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        n = int(qty) if qty.strip() else 0;
        if not name.strip() {
            error = "Name is required";
            return;
        }
        if not (n >= 1) {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        root spawn AddItem(name=name, qty=n);
        name = "";
        qty = "1";
        await load();
    }

    async def use_one(item_id: str) {
        root spawn UseItem(item_id=item_id, qty=1);
        await load();
    }

    <div>
        <h1>Pantry</h1>
        <form onSubmit={add}>
            <input
                value={name}
                placeholder="Item name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <input
                type="number"
                value={qty}
                placeholder="Quantity"
                onChange={lambda (e: ChangeEvent) { qty = e.target.value; }}
            />
            <button type="submit">Add</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[
                <li key={jid(it)}>
                    {it.name} x{it.qty}
                    <button onClick={lambda { use_one(jid(it)); }}>Use one</button>
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
