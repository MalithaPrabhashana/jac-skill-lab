import from ..pantry { Item, ListItems }

def:pub LowPage -> JsxPage {
    has items: list[Item] = [];

    can with entry { load(); }

    async def load {
        res = root spawn ListItems();
        items = [i for i in res.reports if i.qty <= 2];
    }

    <div>
        {not items and <p>Nothing is running low</p>}
        <ul>
            {[
                <li key={jid(it)}>{it.name} x{it.qty}</li>
                for it in items
            ]}
        </ul>
    </div>
}
