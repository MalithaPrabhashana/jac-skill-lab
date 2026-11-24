"""Running low page ("/low"): items whose quantity is 2 or less."""

import from pantry { Item, ListItems }

def:pub Low -> JsxPage {
    has items: list[Item] = [];

    async def refresh {
        result = await (root spawn ListItems());
        items = result.reports;
    }

    can with entry {
        refresh();
    }

    low_items = [it for it in items if it.qty <= 2];

    <div>
        {len(low_items) == 0 and <p>Nothing is running low</p>}
        <ul>
            {[<li key={jid(it)}>{f"{it.name} x{it.qty}"}</li> for it in low_items]}
        </ul>
    </div>
}
