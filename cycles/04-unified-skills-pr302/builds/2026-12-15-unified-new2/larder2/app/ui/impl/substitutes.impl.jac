impl Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement {
    has picked: str = "";
    has asking: bool = False;
    has problem: str = "";
    has found: list[Substitution] = [];
    has asked_for: str = "";

    can with [recipe_id] entry {
        picked = "";
        found = [];
        problem = "";
        asked_for = "";
    }

    chosen = picked if picked in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if chosen == "" {
            return;
        }
        asking = True;
        problem = "";
        found = [];
        try {
            got: SubstituteResult = await suggest_substitutes(recipe_id, chosen);
            if got.ok {
                found = got.suggestions;
                asked_for = chosen;
            } else {
                problem = got.error;
            }
        } except RemoteError as err {
            problem = "Couldn't reach the AI: " + err.detail;
        }
        asking = False;
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>Substitutes</h2>
            <p className="muted">This recipe has no allergens to swap out.</p>
        </div>;
    }

    return <div className="card stack">
        <div>
            <h2>Substitutes</h2>
            <p
                className="muted small"
            >Pick an allergen and AI suggests swaps for the ingredients that bring it in.</p>
        </div>
        <div className="row">
            <label className="field">
                <span>Allergen</span>
                <select
                    name="substitute-allergen"
                    value={chosen}
                    disabled={asking}
                    onChange={lambda (e: any) { picked = e.target.value; }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </label>
            <button className="primary" onClick={ask} disabled={asking}>
                {"Asking…" if asking else "Suggest substitutes"}
            </button>
        </div>
        {<Spinner label={f"Asking AI for {chosen}-free swaps…"} /> if asking else None}
        <Problem text={problem} retry={ask} />
        {<ul className="suggestions">
            {[
                <li key={str(n)} className="suggestion">
                    <div>
                        <span className="muted">Instead of </span>
                        <strong>{s.ingredient}</strong>
                        {<span className="muted small"> (in {s.brought_by})</span>
                            if s.brought_by != ""
                            else None}
                    </div>
                    <div className="swap">→ {s.substitute}</div>
                    <div className="muted small">{s.reason}</div>
                </li>
                for (n, s) in enumerate(found)
            ]}
        </ul>
            if len(found) > 0
            else None}
        {<p
            className="muted small"
        >Suggestions for {asked_for}. Nothing in the recipe is changed.</p>
            if len(found) > 0
            else None}
    </div>;
}
