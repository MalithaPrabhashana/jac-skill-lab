"""shopping - Client-Side UI."""

import from .components.ItemRow { ItemRow }

import from list { Item, AddItem, ListItems, RemoveItem }

def:pub app -> JsxElement {
    has items: list[Item] = [],
        name: str = "";

    # Load existing items once, when the component first mounts.
    can with entry {
        loadItems();
    }

    async def loadItems -> None;
    async def addItem(e: FormEvent) -> None;
    async def removeItem(id: str) -> None;

    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
            "color": "#1a1a2e"
        }}
    >
        <h1>Shopping List</h1>
        <form
            onSubmit={addItem}
            style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1.5rem"}}
        >
            <input
                type="text"
                value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                placeholder="Item"
                style={{
                    "flex": "1",
                    "padding": "0.6rem",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            />
            <button
                type="submit"
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                Add
            </button>
        </form>
        {
            <p style={{"color": "#666"}}>Nothing to buy</p> if len(items) == 0 else
            [
                <ItemRow
                    key={item.id}
                    name={item.name}
                    onRemove={lambda () { removeItem(item.id); }}
                />
                for item in items
            ]
        }
    </div>
}
