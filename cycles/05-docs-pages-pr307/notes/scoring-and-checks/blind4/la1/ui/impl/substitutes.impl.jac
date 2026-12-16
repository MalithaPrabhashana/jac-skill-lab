impl Substitutes(recipeId: str, allergens: list[str]) -> JsxElement {
    has picked: str = "";
    has busy: bool = False;
    has result: SubstituteResult | None = None;
    has problem: str = "";

    chosen = picked if picked in allergens else (allergens[0] if len(allergens) > 0 else "");

    async def ask {
        if chosen == "" {
            return;
        }
        busy = True;
        problem = "";
        result = None;
        try {
            got: SubstituteResult = await suggest_substitutes(recipeId, chosen);
            if got.ok {
                result = got;
            } else {
                problem = got.error;
            }
        } except RemoteError as err {
            problem = f"Couldn't reach Larder's server: {err.detail}";
        }
        busy = False;
    }

    def pick(a: str) {
        picked = a;
        result = None;
        problem = "";
    }

    if len(allergens) == 0 {
        return <div className="card">
            <h2>Substitutes</h2>
            <p className="empty">Nothing to replace: this recipe has no allergens.</p>
        </div>;
    }
    return <div className="card stack">
        <h2>Substitutes with AI</h2>
        <p
            className="hint"
        >Pick an allergen, and the AI suggests what could replace the ingredients that bring it in.</p>
        <div className="inline-form">
            <label className="field">
                <span>Allergen to avoid</span>
                <select
                    value={chosen}
                    disabled={busy}
                    onChange={lambda (e: any) { pick(e.target.value); }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </label>
            <button className="btn primary" type="button" disabled={busy} onClick={ask}>
                {"Asking…" if busy else "Suggest substitutes"}
            </button>
        </div>
        {<Loading text="Asking the AI for substitutes…" /> if busy else None}
        <Problem message={problem} onRetry={ask} />
        {<div className="stack">
            <p className="hint">{result.allergen} comes from {", ".join(result.brought_by)}.</p>
            <ul className="suggestions">
                {[
                    <li key={str(n)} className="suggestion">
                        <div>
                            <span className="muted">{s.ingredient} → </span>
                            <span className="swap">{s.suggestion}</span>
                        </div>
                        <p>{s.reason}</p>
                    </li>
                    for (n, s) in enumerate(result.items)
                ]}
            </ul>
        </div>
            if result is not None and not busy
            else None}
    </div>;
}
