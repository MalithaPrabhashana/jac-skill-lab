import from pantry { Item, AddItem, ListItems, UseItem }

def:pub Home -> JsxPage {
    has name: str = "",
        qtyInput: str = "",
        error: str = "",
        items: list[Item] = [];

    can with entry {
        loadItems();
    }

    async def loadItems {
        result = root spawn ListItems();
        items = result.reports;
    }

    async def handleSubmit(e: FormEvent) -> None {
        e.preventDefault();
        trimmed = name.strip();
        if not trimmed {
            error = "Name is required";
            return;
        }
        qtyVal = 0;
        try {
            qtyVal = int(qtyInput.strip());
        } except Exception {
            qtyVal = 0;
        }
        if qtyVal < 1 {
            error = "Quantity must be at least 1";
            return;
        }
        error = "";
        root spawn AddItem(name=trimmed, qty=qtyVal);
        name = "";
        qtyInput = "";
        loadItems();
    }

    async def handleUse(item_id: str) {
        root spawn UseItem(item_id=item_id, qty=1);
        loadItems();
    }

    <div>
        <form onSubmit={handleSubmit}>
            <input type="text" value={name} placeholder="Item name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }} />
            <input type="number" value={qtyInput} placeholder="Quantity"
                onChange={lambda (e: ChangeEvent) { qtyInput = e.target.value; }} />
            <button type="submit">Add</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[
                <li key={jid(item)}>
                    {f"{item.name} x{item.qty}"}
                    <button onClick={lambda () { handleUse(jid(item)); }}>Use one</button>
                </li>
                for item in items
            ]}
        </ul>
    </div>
}
