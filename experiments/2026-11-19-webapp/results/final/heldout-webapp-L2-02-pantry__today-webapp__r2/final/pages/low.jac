import from pantry { Item, ListItems }

def:pub Low -> JsxPage {
    has items: list[Item] = [];

    can with entry {
        loadItems();
    }

    async def loadItems {
        result = root spawn ListItems();
        items = result.reports;
    }

    low = [i for i in items if i.qty <= 2];

    <div>
        {[
            <div key={jid(item)}>{f"{item.name} x{item.qty}"}</div>
            for item in low
        ] if low else <p>Nothing is running low</p>}
    </div>
}
