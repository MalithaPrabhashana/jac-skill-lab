impl Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement {
    has chosen: str = "";
    has asking: bool = False;
    has error: str = "";
    has result: SubOutcome | None = None;

    pick = chosen if chosen in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if pick == "" {
            return;
        }
        asking = True;
        error = "";
        result = None;
        try {
            out = await suggest_substitutes(recipe_id, pick);
            if out.ok {
                result = out;
            } else {
                error = out.error;
            }
        } except RemoteError as e {
            error = "Couldn't reach Larder: " + (e.detail or "the request failed") + ".";
        }
        asking = False;
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>Substitutes</h2>
            <p
                className="muted small"
            >This recipe has no allergens from the list, so there's nothing to replace.</p>
        </div>;
    }

    return <div className="card">
        <h2>Substitutes</h2>
        <p
            className="muted small"
        >Pick an allergen and the AI suggests replacements for the ingredients that bring it in.</p>
        <div className="row">
            <select
                value={pick}
                aria-label="Allergen"
                disabled={asking}
                onChange={lambda (e: any) {
                    chosen = e.target.value;
                    result = None;
                    error = "";
                }}
            >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            <button className="primary" onClick={ask} disabled={asking}>
                {"Asking…" if asking else "Suggest substitutes"}
            </button>
        </div>
        <div style={{"marginTop": "0.75rem"}}>
            {<Loading text="The AI is thinking of substitutes…" /> if asking else None}
            <ErrorNote message={error} onRetry={ask} />
            {<div>
                <p className="small muted">
                    {f"Without {result.allergen}: replacing " + ", ".join(result.ingredients)}
                </p>
                {[
                    <div className="suggestion" key={str(n)}>
                        <div><strong>{s.ingredient}</strong> → {s.substitute}</div>
                        <div className="small muted">{s.reason}</div>
                    </div>
                    for (n, s) in enumerate(result.items)
                ]}
            </div>
                if result is not None and not asking
                else None}
        </div>
    </div>;
}
