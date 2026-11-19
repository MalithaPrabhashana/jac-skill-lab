import from ..pantry { Item, AddItem, ListItems, UseItem }

def:pub ItemsPage -> JsxPage {
    has items: list[Item] = [];
    has name: str = "";
    has qty: str = "";
    has error: str = "";

    async def loadItems {
        result = root spawn ListItems();
        items = result.reports;
    }

    can mount with entry {
        loadItems();
    }

    async def handleSubmit(e: any) {
        e.preventDefault();
        trimmed = name.strip();
        if len(trimmed) == 0 {
            error = "Name is required";
            return;
        }
        qtyNum = 0;
        if len(qty.strip()) > 0 {
            try {
                qtyNum = int(qty);
            } except Exception {
                qtyNum = 0;
            }
        }
        if qtyNum < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        root spawn AddItem(name=trimmed, qty=qtyNum);
        name = "";
        qty = "";
        await loadItems();
    }

    async def handleUse(itemId: str) {
        root spawn UseItem(item_id=itemId, qty=1);
        await loadItems();
    }

    <div>
        <form onSubmit={handleSubmit}>
            <input
                type="text"
                placeholder="Item name"
                value={name}
                onChange={lambda(e: any) { name = e.target.value; }}
            />
            <input
                type="number"
                placeholder="Quantity"
                value={qty}
                onChange={lambda(e: any) { qty = e.target.value; }}
            />
            <button type="submit">Add</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {for item in items {
                <li key={jid(item)}>
                    {item.name} x{item.qty}
                    {" "}
                    <button onClick={lambda() { handleUse(jid(item)); }}>Use one</button>
                </li>
            }}
        </ul>
    </div>
}
