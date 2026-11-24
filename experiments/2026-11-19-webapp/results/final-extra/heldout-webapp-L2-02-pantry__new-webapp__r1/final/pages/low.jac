import from pantry { Item, ListItems }

def:pub LowPage -> JsxPage {
    has items: list[Item] = [];

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = [it for it in res.reports if it.qty <= 2];
    }

    <div>
        {
            <p>Nothing is running low</p>
            if len(items) == 0
            else
            <ul>
                {[
                    <li key={jid(it)}>{it.name} x{it.qty}</li>
                    for it in items
                ]}
            </ul>
        }
    </div>
}
