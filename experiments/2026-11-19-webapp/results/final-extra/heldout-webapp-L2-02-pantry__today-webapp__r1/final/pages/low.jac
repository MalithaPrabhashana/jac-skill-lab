"""Pantry - items running low."""

import from pantry { Item, ListItems }

def:pub Low -> JsxPage {
    has items: list[Item] = [];

    can with entry {
        refresh();
    }

    async def refresh {
        result = root spawn ListItems();
        items = result.reports;
    }

    low_items = [it for it in items if it.qty <= 2];

    <div>
        <ul>
            {[
                <li key={jid(it)}>{it.name} x{it.qty}</li>
                for it in low_items
            ]}
        </ul>
        {(<p>Nothing is running low</p>) if len(low_items) == 0 else None}
    </div>
}
