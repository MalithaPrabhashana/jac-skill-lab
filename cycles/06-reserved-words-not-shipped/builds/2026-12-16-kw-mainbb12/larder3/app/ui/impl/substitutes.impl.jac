impl Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement {
    has chosen: str = "";
    has asking: bool = False;
    has error: str = "";
    has reply: SubstituteReply | None = None;

    can with [recipe_id] entry {
        chosen = "";
        reply = None;
        error = "";
    }

    current = chosen if chosen in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if current == "" or asking {
            return;
        }
        error = "";
        reply = None;
        asking = True;
        try {
            got: SubstituteReply = await suggest_substitutes(recipe_id, current);
            if got.error != "" {
                error = got.error;
            } else {
                reply = got;
            }
        } except RemoteError as e {
            error = "Couldn't reach the AI: " + e.detail;
        }
        asking = False;
    }

    if len(allergens) == 0 {
        return <p className="muted small">Nothing to substitute: no allergens here.</p>;
    }
    return <div>
        <div className="row">
            <div className="field" style={{"marginBottom": "0"}}>
                <label htmlFor="sub-allergen">Make it free of</label>
                <select
                    id="sub-allergen"
                    value={current}
                    disabled={asking}
                    onChange={lambda (e: any) {
                        chosen = e.target.value;
                        reply = None;
                        error = "";
                    }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </div>
            <button className="btn primary" onClick={ask} disabled={asking}>
                {"Asking…" if asking else "✨ Suggest substitutes"}
            </button>
        </div>
        {<Loading text={"Asking the AI for " + current + "-free swaps…"} /> if asking else None}
        <ErrorBox message={error} onRetry={ask} />
        {<ul className="list" style={{"marginTop": "0.5rem"}}>
            {[
                <li key={s.ingredient + s.substitute} style={{"display": "block"}}>
                    <div><s className="muted">{s.ingredient}</s> → <b>{s.substitute}</b></div>
                    {<div className="muted small">in {" › ".join(s.via)}</div>
                        if len(s.via) > 0
                        else None}
                    <div className="small">{s.reason}</div>
                </li>
                for s in reply.items
            ]}
        </ul>
            if reply is not None
            else None}
    </div>;
}
