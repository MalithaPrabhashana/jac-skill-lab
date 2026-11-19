"""login - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from endpoints { Counter, GetVisits, IncrementVisits }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
