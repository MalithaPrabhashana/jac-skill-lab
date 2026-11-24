"""login - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from endpoints { Counter, get_visits, add_visit }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
