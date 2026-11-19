"""lunchpoll - Entry Point.

Combines server-side endpoints with the client-side UI.
"""

import from poll { Choice, vote, tally }

# Client-side UI

def:pub app -> JsxElement {
    has choices: list[Choice] = [],
        text: str = "";

    async def loadTally {
        choices = await tally();
    }

    # Load the tally once, when the component first mounts.
    can with entry {
        loadTally();
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        await vote(text);
        text = "";
        await loadTally();
    }

    <div
        style={{
            "maxWidth": "600px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
            "color": "#1a1a2e"
        }}
    >
        <h1>Lunch Poll</h1>
        <form
            onSubmit={handleSubmit}
            style={{"display": "flex", "gap": "0.5rem", "marginBottom": "1.5rem"}}
        >
            <input
                type="text"
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Lunch idea"
                style={{
                    "flex": "1",
                    "padding": "0.6rem",
                    "border": "1px solid #ddd",
                    "borderRadius": "6px"
                }}
            />
            <button
                type="submit"
                style={{
                    "padding": "0.6rem 1.2rem",
                    "backgroundColor": "#4CAF50",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "6px",
                    "cursor": "pointer"
                }}
            >
                Vote
            </button>
        </form>
        <div>
            {[
                <div key={c.name}>{f"{c.name}: {c.votes}"}</div>
                for c in choices
            ]}
        </div>
    </div>
}
