import from pantry { Item, ListItems }

def:pub LowPage -> JsxPage {
    has low: list[Item] = [],
        loaded: bool = False;

    can with entry {
        load();
    }

    async def load {
        result = root spawn ListItems();
        all_items: list[Item] = result.reports;
        low = [it for it in all_items if it.qty <= 2];
        loaded = True;
    }

    <div>
        <h1>Low stock</h1>
        {<p>Nothing is running low</p> if loaded and len(low) == 0 else None}
        <ul>
            {[<li key={jid(it)}>{it.name} x{it.qty}</li> for it in low]}
        </ul>
    </div>
}
