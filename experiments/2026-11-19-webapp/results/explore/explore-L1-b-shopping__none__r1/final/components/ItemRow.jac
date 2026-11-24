"""A single shopping list item with a Remove button."""

def:pub ItemRow(name: str, onRemove: Callable[[], None]) -> JsxElement {
    <div
        style={{
            "display": "flex",
            "justifyContent": "space-between",
            "alignItems": "center",
            "padding": "0.75rem 1rem",
            "marginBottom": "0.5rem",
            "backgroundColor": "#f8f9fa",
            "border": "1px solid #e9ecef",
            "borderRadius": "8px"
        }}
    >
        <span>{name}</span>
        <button
            onClick={onRemove}
            style={{
                "padding": "0.4rem 0.8rem",
                "backgroundColor": "#e74c3c",
                "color": "white",
                "border": "none",
                "borderRadius": "6px",
                "cursor": "pointer"
            }}
        >
            Remove
        </button>
    </div>
}
