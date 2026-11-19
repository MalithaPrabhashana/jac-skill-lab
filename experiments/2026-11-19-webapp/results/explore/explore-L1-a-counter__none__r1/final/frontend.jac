"""counter - Client-Side UI."""

import from endpoints { Counter, GetCount, Increment, Reset }

def:pub app -> JsxElement {
    has count: int = 0;

    # Load the server-side count once, when the component first mounts.
    can with entry {
        loadCount();
    }

    async def loadCount -> None;
    async def addOne -> None;
    async def resetCount -> None;

    <div
        style={{
            "maxWidth": "400px",
            "margin": "4rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
            "color": "#1a1a2e",
            "textAlign": "center"
        }}
    >
        <h1>Counter</h1>
        <p style={{"fontSize": "2rem", "margin": "1.5rem 0"}}>Count: {count}</p>
        <div style={{"display": "flex", "gap": "0.5rem", "justifyContent": "center"}}>
            <button
                onClick={addOne}
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer",
                    "fontSize": "1rem"
                }}
            >
                Add one
            </button>
            <button
                onClick={resetCount}
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#f8f9fa",
                    "color": "#333",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px",
                    "cursor": "pointer",
                    "fontSize": "1rem"
                }}
            >
                Reset
            </button>
        </div>
    </div>
}
