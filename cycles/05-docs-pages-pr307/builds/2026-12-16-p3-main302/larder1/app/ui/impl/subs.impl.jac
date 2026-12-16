impl SubstitutePanel(recipe_id: str, allergens: list[str]) -> JsxElement {
    has picked: str = "";
    has busy: bool = False;
    has error: str = "";
    has answer: SubstituteAnswer | None = None;

    async def ask {
        chosen = picked if picked != "" else (allergens[0] if len(allergens) > 0 else "");
        if chosen == "" {
            return;
        }
        busy = True;
        error = "";
        answer = None;
        try {
            got = await suggest_substitutes(recipe_id, chosen);
            if got.error != "" {
                error = got.error;
            } else {
                answer = got;
            }
        } except RemoteError as e {
            error = "Couldn't reach the AI: " + e.detail;
        }
        busy = False;
    }

    can with [recipe_id] entry {
        picked = "";
        answer = None;
        error = "";
    }

    if len(allergens) == 0 {
        return <p
            className="muted"
        >Nothing to substitute: this recipe has none of the allergens Larder tracks.</p>;
    }
    current = picked if picked != "" else allergens[0];
    return <div className="stack">
        <div className="row">
            <label className="field grow">
                <span>Make it without</span>
                <select
                    value={current}
                    onChange={lambda (e: any) {
                        picked = e.target.value;
                        answer = None;
                        error = "";
                    }}
                >{[<option key={a} value={a}>{a}</option> for a in allergens]}</select>
            </label>
            <button className="btn primary" onClick={ask} disabled={busy}>
                {"Asking…" if busy else "Suggest substitutes"}
            </button>
        </div>
        {<Spinner label={f"Asking the AI for {current}-free substitutes…"} /> if busy else None}
        <ErrorBox message={error} onRetry={ask} />
        {<ul className="list stack">
            {[
                <li key={str(i)} className="suggest">
                    <div><span className="muted">{s.ingredient}{f" (in {s.where.split(' → ')[-1]})"
                                if " → " in s.where
                                else ""} →</span> <span className="swap">{s.substitute}</span></div>
                    <div className="small">{s.reason}</div>
                </li>
                for (i, s) in enumerate(answer.suggestions)
            ]}
        </ul>
            if answer is not None and not busy
            else None}
    </div>;
}
