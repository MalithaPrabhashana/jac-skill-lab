"""shopping - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from list { Item, AddItem, ListItems, RemoveItem }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
