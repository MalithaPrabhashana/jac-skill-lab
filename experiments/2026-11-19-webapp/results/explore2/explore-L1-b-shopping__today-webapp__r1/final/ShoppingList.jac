import from .store { Item, list_items, add_item, remove_item }

def:pub ShoppingList -> JsxElement {
    has items: list[Item] = [];
    has new_name: str = "";

    async def load {
        items = await list_items();
    }

    async can with entry {
        await load();
    }

    def handle_change(e: ChangeEvent) {
        new_name = e.target.value;
    }

    async def handle_add {
        result = await add_item(new_name);
        if result is not None {
            new_name = "";
            await load();
        }
    }

    async def handle_remove(id: str) {
        await remove_item(id);
        await load();
    }

    <div>
        <input placeholder="Item" value={new_name} onChange={handle_change} />
        <button onClick={handle_add}>Add</button>
        {
            if len(items) == 0 {
                <p>Nothing to buy</p>
            } else {
                <ul>
                    {[
                        <li key={jid(item)}>
                            {item.name}
                            <button onClick={lambda (_e: MouseEvent) { handle_remove(jid(item)); }}>Remove</button>
                        </li>
                        for item in items
                    ]}
                </ul>
            }
        }
    </div>
}
