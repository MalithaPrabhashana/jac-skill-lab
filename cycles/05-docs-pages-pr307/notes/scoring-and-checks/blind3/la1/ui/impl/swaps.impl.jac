impl SubstitutePanel(recipe_id: str, allergens: list[str]) -> JsxElement {
    has chosen: str = "";
    has busy: bool = False;
    has error: str = "";
    has result: SubstituteResult | None = None;

    async def ask {
        if chosen == "" {
            error = "Pick an allergen first.";
            return;
        }
        busy = True;
        error = "";
        result = None;
        try {
            answer: SubstituteResult = await suggest_substitutes(recipe_id, chosen);
            if answer.ok {
                result = answer;
            } else {
                error = answer.error;
            }
        } except RemoteError as problem {
            error = "Couldn't reach Larder's server: " + problem.detail;
        }
        busy = False;
    }

    can with [recipe_id] entry {
        chosen = "";
        result = None;
        error = "";
    }

    if len(allergens) == 0 {
        return <section className="card" aria-labelledby="swap-title">
            <h2 id="swap-title">Substitutes</h2>
            <p className="muted">Nothing to swap: this recipe has none of the listed allergens.</p>
        </section>;
    }

    return <section className="card" aria-labelledby="swap-title">
        <h2 id="swap-title">✦ Substitutes</h2>
        <p
            className="muted small"
            style={{"marginBottom": "12px"}}
        >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
        <div className="toggle-group" role="radiogroup" aria-label="Allergen to avoid">
            {[
                <button
                    key={a}
                    type="button"
                    role="radio"
                    aria-checked={chosen == a}
                    className={"toggle chip-" + a + (" on" if chosen == a else "")}
                    onClick={lambda {
                        chosen = a;
                        error = "";
                        result = None;
                    }}
                >{a}</button>
                for a in allergens
            ]}
        </div>
        <div className="actions" style={{"marginTop": "12px"}}>
            <button
                type="button"
                className="btn btn-primary"
                onClick={ask}
                disabled={busy or chosen == ""}
            >
                {"Asking…"
                    if busy
                    else ("Suggest substitutes" if chosen == "" else "Suggest swaps for " + chosen)}
            </button>
        </div>
        {<Spinner label={"Finding " + chosen + "-free swaps…"} /> if busy else None}
        {<div style={{"marginTop": "12px"}}>
            <ErrorNote message={error} onRetry={ask if chosen != "" else None} />
        </div>
            if error != ""
            else None}
        {<div className="suggestions" aria-live="polite">
            {[
                <article key={str(i)} className="suggestion">
                    <div className="suggestion-head">
                        <span>{s.ingredient}</span>
                        {<span className="muted small">(in {s.through})</span>
                            if s.through != ""
                            else None}
                        <span className="arrow" aria-label="swap for">→</span>
                        <span>{s.suggestion}</span>
                    </div>
                    <p>{s.reason}</p>
                </article>
                for (i, s) in enumerate(result.suggestions)
            ]}
            <p
                className="hint"
            >Suggestions from AI. Check them against your own needs before you cook.</p>
        </div>
            if result is not None and not busy
            else None}
    </section>;
}
