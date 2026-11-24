"""Todo App - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from .server.todos { Todo, ListTodos, AddTodo, ToggleTodo, DeleteTodo }

# Client-side UI

import from .frontend { app as ClientApp }

def:pub app -> JsxElement {
    <ClientApp/>
}
