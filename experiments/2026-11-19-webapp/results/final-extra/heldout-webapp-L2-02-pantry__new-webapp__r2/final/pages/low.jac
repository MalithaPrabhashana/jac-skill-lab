import from pantry { Item, ListItems }

def:pub LowPage -> JsxPage {
    has items: list[Item] = [];

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = res.reports;
    }

    low: list[Item] = [it for it in items if it.qty <= 2];

    <div>
        {len(low) == 0 and <p>Nothing is running low</p>}
        <ul>
            {[
                <li key={jid(it)}>
                    <span>{f"{it.name} x{it.qty}"}</span>
                </li>
                for it in low
            ]}
        </ul>
    </div>
}
