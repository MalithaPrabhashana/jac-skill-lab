impl SubstitutesPanel(recipe_id: str, allergens: list[str]) -> JsxElement {
    has chosen: str = "";
    has asking: bool = False;
    has problem: str = "";
    has suggestions: list[Suggestion] = [];
    has asked_for: str = "";

    async def ask {
        pick = chosen if chosen != "" else (allergens[0] if len(allergens) > 0 else "");
        if pick == "" {
            return;
        }
        asking = True;
        problem = "";
        suggestions = [];
        try {
            got: SubstituteResult = await find_substitutes(recipe_id, pick);
            if got.ok {
                suggestions = got.suggestions;
                asked_for = pick;
            } else {
                problem = got.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach the AI: " + err.detail;
        }
        asking = False;
    }

    if len(allergens) == 0 {
        return <section className="card" aria-labelledby="subs">
            <h2 id="subs">Substitutes</h2>
            <p className="muted">No listed allergens to replace.</p>
        </section>;
    }
    return <section className="card" aria-labelledby="subs">
        <h2 id="subs">Substitutes</h2>
        <p
            className="muted small-text"
        >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
        <div className="row">
            <div className="field">
                <label htmlFor="sub-allergen">Avoid</label>
                <select
                    id="sub-allergen"
                    value={chosen if chosen != "" else allergens[0]}
                    onChange={lambda (e: any) { chosen = e.target.value; }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </div>
            <div className="field" style={{"flex": "0 0 auto"}}>
                <button type="button" className="primary" disabled={asking} onClick={ask}>
                    {"Asking…" if asking else "Ask AI"}
                </button>
            </div>
        </div>
        {<Loading text="AI is thinking of substitutes…" /> if asking else None}
        {<ErrorNote text={problem} on_retry={ask} /> if problem != "" and not asking else None}
        {<div>
            <h3>Without {asked_for}</h3>
            {[
                <div key={s.ingredient + s.substitute} className="suggestion">
                    <div><strong>{s.ingredient}</strong> → <strong>{s.substitute}</strong></div>
                    <div className="muted small-text">{s.reason}</div>
                </div>
                for s in suggestions
            ]}
        </div>
            if len(suggestions) > 0 and not asking
            else None}
    </section>;
}
