"""counter - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from endpoints { Counter, GetCount, Increment, Reset }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
