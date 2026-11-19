"""All items page ("/"): add items, see the list, use one at a time."""

import from pantry { Item, AddItem, ListItems, UseItem }

def:pub Home -> JsxPage {
    has items: list[Item] = [];
    has name_value: str = "";
    has qty_value: str = "";
    has error_msg: str = "";

    async def refresh {
        result = await (root spawn ListItems());
        items = result.reports;
    }

    can with entry {
        refresh();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        trimmed = name_value.strip();
        if len(trimmed) == 0 {
            error_msg = "Name is required";
            return;
        }
        qty_num = 0;
        if len(qty_value) > 0 {
            qty_num = int(qty_value);
        }
        if qty_num < 1 {
            error_msg = "Quantity must be at least 1";
            return;
        }
        error_msg = "";
        await (root spawn AddItem(name=trimmed, qty=qty_num));
        name_value = "";
        qty_value = "";
        await refresh();
    }

    async def handle_use(item_id: str) {
        await (root spawn UseItem(item_id=item_id, qty=1));
        await refresh();
    }

    <div>
        <form onSubmit={handle_submit}>
            <input
                type="text"
                placeholder="Item name"
                value={name_value}
                onChange={lambda (e: ChangeEvent) { name_value = e.target.value; }}
            />
            <input
                type="number"
                placeholder="Quantity"
                value={qty_value}
                onChange={lambda (e: ChangeEvent) { qty_value = e.target.value; }}
            />
            <button type="submit">Add</button>
        </form>
        {error_msg and <p>{error_msg}</p>}
        <ul>
            {[
                <li key={jid(it)}>
                    {f"{it.name} x{it.qty}"}
                    {" "}
                    <button onClick={lambda (e: MouseEvent) { handle_use(jid(it)); }}>Use one</button>
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
