"""Pantry - all items page."""

import from pantry { Item, AddItem, ListItems, UseItem }

def:pub Home -> JsxPage {
    has name_val: str = "",
        qty_val: str = "",
        error: str = "",
        items: list[Item] = [];

    can with entry {
        refresh();
    }

    async def refresh {
        result = root spawn ListItems();
        items = result.reports;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        clean_name = name_val.strip();
        qty_str = qty_val.strip();
        qty_num = int(qty_str) if qty_str.isdigit() else 0;
        if not clean_name {
            error = "Name is required";
        } elif qty_num < 1 {
            error = "Quantity must be at least 1";
        } else {
            error = "";
            root spawn AddItem(name=clean_name, qty=qty_num);
            name_val = "";
            qty_val = "";
            refresh();
        }
    }

    async def use_one(item_id: str) {
        root spawn UseItem(item_id=item_id, qty=1);
        refresh();
    }

    def make_use_handler(item_id: str) -> any {
        return lambda (e: MouseEvent) { use_one(item_id); };
    }

    <div>
        <form onSubmit={handle_submit}>
            <input
                type="text"
                value={name_val}
                onChange={lambda (e: ChangeEvent) { name_val = e.target.value; }}
                placeholder="Item name"
            />
            <input
                type="number"
                value={qty_val}
                onChange={lambda (e: ChangeEvent) { qty_val = e.target.value; }}
                placeholder="Quantity"
            />
            <button type="submit">Add</button>
        </form>
        {(<p>{error}</p>) if error else None}
        <ul>
            {[
                <li key={jid(it)}>{it.name} x{it.qty} <button onClick={make_use_handler(jid(it))}>Use one</button></li>
                for it in items
            ]}
        </ul>
    </div>
}
