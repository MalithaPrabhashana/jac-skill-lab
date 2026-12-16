impl Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement {
    has chosen: str = "";
    has asking: bool = False;
    has problem: str = "";
    has result: Suggestions | None = None;

    can with [recipe_id] entry {
        chosen = "";
        problem = "";
        result = None;
    }

    pick = chosen if chosen in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if pick == "" {
            return;
        }
        problem = "";
        result = None;
        asking = True;
        try {
            got: Suggestions = await suggest_substitutes(recipe_id, pick);
            if got.error != "" {
                problem = got.error;
            } else {
                result = got;
            }
        } except RemoteError as err {
            problem = err.detail or "Couldn't reach Larder. Check your connection and try again.";
        }
        asking = False;
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>Substitutes</h2>
            <p
                className="muted"
            >This recipe has none of the six allergens, so there's nothing to swap.</p>
        </div>;
    }
    return <div className="card">
        <h2>Substitutes with AI</h2>
        <div className="row wrap">
            <label className="grow">Avoid
                <select
                    name="allergen"
                    value={pick}
                    onChange={lambda (e: any) {
                        chosen = e.target.value;
                        result = None;
                        problem = "";
                    }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select></label>
            <button className="primary" disabled={asking} onClick={ask}>
                {"Asking…" if asking else "Suggest"}
            </button>
        </div>
        {<Spinner label="Asking AI for substitutes…" /> if asking else None}
        <ErrorBox message={problem} onRetry={ask} />
        {<div>
            {[
                <div key={str(n)} className="suggest">
                    <div>
                        <strong>{s.replaces}</strong>
                        {" → "}
                        <strong className="accent">{s.use_instead}</strong>
                    </div>
                    {<div className="path">{s.path}</div> if s.path != "" else None}
                    <div className="small">{s.reason}</div>
                </div>
                for (n, s) in enumerate(result.items)
            ]}
        </div>
            if result is not None
            else None}
    </div>;
}
