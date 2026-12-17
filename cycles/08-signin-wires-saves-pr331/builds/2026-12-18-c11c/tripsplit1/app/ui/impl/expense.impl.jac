impl ExpenseForm(
    view: TripView,
    editing: ExpenseView | None,
    onSaved: Callable[[TripView], None],
    onCancel: Callable[[], None],
) -> JsxElement {
    has what: str = editing.what if editing is not None else "";
    has amount: str = money_text(editing.amount) if editing is not None else "";
    has payer: str = editing.payer if editing is not None else view.me;
    has mode: str = "exact" if editing is not None and editing.exact else "equal";
    has among: list[str] = [s.user for s in editing.shares]
        if editing is not None
        else [m.user for m in view.members if m.current];
    has exact: dict[str, str] = {s.user: money_text(s.cents) for s in editing.shares}
        if editing is not None and editing.exact
        else {};
    has error: str = "";
    has busy: bool = False;

    current = [m for m in view.members if m.current];
    total = cents_of(amount);
    chosen = [m.user for m in current if m.user in among];
    n = len(chosen);
    each = {u: (total // n + (1 if i < total % n else 0)) for (i, u) in enumerate(chosen)}
        if total > 0 and n > 0
        else {};
    assigned = sum([max(cents_of(exact.get(m.user, "")), 0) for m in current]);
    left = total - assigned;

    async def submit(e: any) {
        e.preventDefault();
        error = "";
        busy = True;
        try {
            v = await save_expense(
                view.id,
                editing.id if editing is not None else "",
                what,
                amount,
                payer,
                among if mode == "equal" else [],
                {u: exact[u] for u in exact if exact[u].strip() != ""} if mode == "exact" else {},
            );
            busy = False;
            onSaved(v);
        } except RemoteError as err {
            busy = False;
            error = err.detail;
        }
    }

    return <form class="card stack editor" onSubmit={submit}>
        <h3>{"Edit expense" if editing is not None else "New expense"}</h3>
        <label class="field">
            <span>What was it for?</span>
            <input
                type="text"
                required
                maxlength="120"
                placeholder="Dinner at Time Out"
                value={what}
                onInput={lambda (e: any) { what = e.target.value; }}
            />
        </label>
        <div class="grid two tight">
            <label class="field">
                <span>Amount ({view.currency})</span>
                <input
                    type="text"
                    inputmode="decimal"
                    required
                    placeholder="0.00"
                    value={amount}
                    onInput={lambda (e: any) { amount = e.target.value; }}
                />
            </label>
            <label class="field">
                <span>Paid by</span>
                <select value={payer} onChange={lambda (e: any) { payer = e.target.value; }}>
                    {[
                        <option value={m.user}>
                            {m.name}
                            {" (you)" if m.user == view.me else ""}
                        </option>
                        for m in current
                    ]}
                </select>
            </label>
        </div>
        <div class="tabs" role="group" aria-label="How it is shared">
            <button
                type="button"
                class={"on" if mode == "equal" else ""}
                aria-pressed={"true" if mode == "equal" else "false"}
                onClick={lambda { mode = "equal"; }}
            >Split equally</button>
            <button
                type="button"
                class={"on" if mode == "exact" else ""}
                aria-pressed={"true" if mode == "exact" else "false"}
                onClick={lambda { mode = "exact"; }}
            >Exact amounts</button>
        </div>
        {<div class="members">
            <div class="spread small">
                <span class="muted">Shared by</span>
                <span class="row">
                    <button
                        type="button"
                        class="link"
                        onClick={lambda { among = [m.user for m in current]; }}
                    >Everyone</button>
                    <button
                        type="button"
                        class="link"
                        onClick={lambda { among = []; }}
                    >No one</button>
                </span>
            </div>
            {[
                <label class="member">
                    <input
                        type="checkbox"
                        checked={m.user in among}
                        onChange={lambda (e: any) { among = (among + [m.user]) if e.target.checked else [u for u in among if u != m.user]; }}
                    />
                    <span>{m.name}</span>
                    <span class="num muted">
                        {money_text(each[m.user]) if m.user in each else ""}
                    </span>
                </label>
                for m in current
            ]}
        </div>
            if mode == "equal"
            else <div class="members">
                {[
                    <label class="member">
                        <span></span>
                        <span>{m.name}</span>
                        <input
                            class="exact"
                            type="text"
                            inputmode="decimal"
                            placeholder="0.00"
                            aria-label={f"{m.name}'s share"}
                            value={exact.get(m.user, "")}
                            onInput={lambda (e: any) {
                                d = dict(exact);
                                d[m.user] = e.target.value;
                                exact = d;
                            }}
                        />
                    </label>
                    for m in current
                ]}
                <p class={"small " + ("pos" if left == 0 and total > 0 else "muted")}>
                    {(
                        "Shares add up to the amount."
                            if left == 0
                            else (
                                f"{money_text(left)} left to assign"
                                    if left > 0
                                    else f"{money_text(-left)} too much"
                            )
                    )
                        if total > 0
                        else "Enter the amount first."}
                </p>
            </div>}
        <p class="error" role="alert">{error}</p>
        <div class="row">
            <button type="submit" class="primary" disabled={busy}>
                {"Save changes" if editing is not None else "Add expense"}
            </button>
            <button type="button" onClick={lambda { onCancel(); }}>Cancel</button>
        </div>
    </form>;
}
