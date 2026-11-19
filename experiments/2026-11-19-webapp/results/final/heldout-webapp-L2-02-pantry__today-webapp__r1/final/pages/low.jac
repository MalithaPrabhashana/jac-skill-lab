import from ..pantry { Item, ListItems }

def:pub LowPage -> JsxPage {
    has items: list[Item] = [];

    async def loadItems {
        result = root spawn ListItems();
        items = result.reports;
    }

    can mount with entry {
        loadItems();
    }

    low = [i for i in items if i.qty <= 2];

    if len(low) == 0 {
        return <p>Nothing is running low</p>;
    }
    <ul>
        {for item in low {
            <li key={jid(item)}>{item.name} x{item.qty}</li>
        }}
    </ul>
}
