import from ..pantry { Item, AddItem, ListItems, UseItem }

def:pub IndexPage -> JsxPage {
    has items: list[Item] = [],
        name: str = "",
        qty_str: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = res.reports;
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        trimmed = name.strip();
        if not trimmed {
            error = "Name is required";
            return;
        }
        if not qty_str.strip().isdigit() {
            error = "Quantity must be at least 1";
            return;
        }
        qty = int(qty_str.strip());
        if qty < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        res = root spawn AddItem(name=trimmed, qty=qty);
        name = "";
        qty_str = "";
        await load();
    }

    async def useOne(id: str) {
        res = root spawn UseItem(item_id=id, qty=1);
        await load();
    }

    <div>
        <form onSubmit={add}>
            <input placeholder="Item name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Quantity" type="number" value={qty_str}
                onChange={lambda (e: ChangeEvent) { qty_str = e.target.value; }}/>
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
