"""A single to-do row: a checkbox, the title (struck through when done), and
a delete button."""

import from ..server.todos { Todo }

def:pub TodoItem(todo: Todo, onToggle: any, onDelete: any) -> JsxElement {
    <div
        style={{
            "display": "flex",
            "alignItems": "center",
            "gap": "0.75rem",
            "padding": "0.6rem 0.25rem",
            "borderBottom": "1px solid #eee"
        }}
    >
        <input
            type="checkbox"
            checked={todo.done}
            onChange={lambda { onToggle(todo.id); }}
        />
        <span
            style={{
                "flex": "1",
                "textDecoration": ("line-through" if todo.done else "none"),
                "color": ("#999" if todo.done else "#1a1a2e")
            }}
        >
            {todo.title}
        </span>
        <button
            onClick={lambda { onDelete(todo.id); }}
            style={{
                "padding": "0.3rem 0.75rem",
                "backgroundColor": "#fee",
                "color": "#c00",
                "border": "1px solid #fcc",
                "borderRadius": "6px",
                "cursor": "pointer"
            }}
        >
            Delete
        </button>
    </div>
}
