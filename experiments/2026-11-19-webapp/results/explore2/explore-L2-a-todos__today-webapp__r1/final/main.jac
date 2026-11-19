"""todos - Entry Point.

Combines the server-side to-do graph with the client-side UI.
"""

import from server { Todo, list_todos, add_todo, toggle_todo, delete_todo }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
