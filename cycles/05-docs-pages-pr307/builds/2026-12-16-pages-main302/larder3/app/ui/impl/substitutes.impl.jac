impl Substitutes(recipeId: str, present: list[str]) -> JsxElement {
    has allergen: str = "";
    has asking: bool = False;
    has problem: str = "";
    has reply: SuggestionReply | None = None;

    chosen = allergen if allergen in present else (present[0] if len(present) > 0 else "");

    async def ask {
        if chosen == "" {
            return;
        }
        asking = True;
        problem = "";
        reply = None;
        try {
            got: SuggestionReply = await suggest_substitutes(recipeId, chosen);
            if got.error != "" {
                problem = got.error;
            } else {
                reply = got;
            }
        } except RemoteError as err {
            problem = f"Couldn't reach the server: {err.detail}";
        }
        asking = False;
    }

    if len(present) == 0 {
        return <section className="card">
            <h2>Substitutes</h2>
            <p
                className="muted"
                style={{"margin": 0}}
            >Nothing to substitute: this recipe has none of the tracked allergens.</p>
        </section>;
    }

    return <section className="card">
        <h2>Substitutes</h2>
        <div className="row" style={{"alignItems": "flex-end"}}>
            <label className="field" style={{"flex": "1"}}>Allergen to avoid
                <select
                    value={chosen}
                    disabled={asking}
                    onChange={lambda (e: any) {
                        allergen = e.target.value;
                        reply = None;
                        problem = "";
                    }}
                >{[<option key={a} value={a}>{a}</option> for a in present]}</select></label>
            <button className="primary" onClick={ask} disabled={asking}>
                {"Asking…" if asking else "Ask AI"}
            </button>
        </div>
        {<Loading text={f"Finding substitutes for {chosen}…"} /> if asking else None}
        <div style={{"marginTop": "0.6rem"}}>
            <Problem message={problem} onRetry={ask if not asking else None} />
        </div>
        {<div style={{"marginTop": "0.6rem"}}>
            {[
                <div key={str(n)} className="suggestion">
                    <div><strong>{s.substitute}</strong></div>
                    <div
                        className="muted"
                        style={{"fontSize": "0.85rem"}}
                    >instead of {s.ingredient}{" in " + s.via if s.via != "" else ""}</div>
                    <div style={{"fontSize": "0.9rem"}}>{s.reason}</div>
                </div>
                for (n, s) in enumerate(reply.suggestions)
            ]}
            {<p className="muted">AI had no suggestions.</p>
                if len(reply.suggestions) == 0
                else None}
        </div>
            if reply is not None
            else None}
    </section>;
}
