impl ExpenseForm(
    trip: str,
    members: list[MemberLine],
    me: str,
    start: ExpenseLine | None,
    done: Callable[[TripView], None],
    cancel: Callable[[], None],
) -> JsxElement {
    has what: str = start.what if start is not None else "";
    has amount: str = show_cents(start.cents) if start is not None else "";
    has payer: str = start.payer if start is not None else me;
    has picked: list[str] = [s.person for s in start.shares]
        if start is not None
        else [m.id for m in members];
    has exact: bool = start.exact if start is not None else False;
    has amounts: dict[str, str] = {s.person: show_cents(s.cents) for s in start.shares}
        if start is not None and start.exact
        else {};
    has problem: str = "";
    has busy: bool = False;

    key = start.id if start is not None else "new";
    total = cents_in(amount);
    sharing = [m.id for m in members if m.id in picked];
    equal = {i: c for (i, c) in zip(sharing, split_equal(total, len(sharing)))}
        if total > 0 and len(sharing) > 0
        else {};
    left = total - sum([cents_in(amounts.get(i, "")) for i in sharing]);
    summary = (
        ("Pick who shares it." if len(sharing) == 0 else "Enter the amount to see each share.")
            if total == 0 or len(sharing) == 0
            else (
                (
                    "The shares add up."
                        if left == 0
                        else (
                            f"{show_cents(left)} left to assign."
                                if left > 0
                                else f"{show_cents(-left)} too much assigned."
                        )
                )
                    if exact
                    else f"Split equally between {len(sharing)}."
            )
    );

    async def save(e: any) {
        e.preventDefault();
        chosen = [m.id for m in members if m.id in picked];
        d = ExpenseDraft(
            what=what,
            amount=amount,
            payer=payer,
            sharers=chosen,
            exact=exact,
            amounts=[amounts.get(i, "") for i in chosen] if exact else [],
        );
        busy = True;
        problem = "";
        try {
            if start is None {
                v: TripView = await new_expense(trip, d);
                done(v);
            } else {
                w: TripView = await edit_expense(trip, start.id, d);
                done(w);
            }
        } except RemoteError as err {
            problem = err.detail;
        }
        busy = False;
    }

    def toggle(id: str, on: bool) {
        picked = (picked + [id])
            if on and id not in picked
            else [x for x in picked if x != id or on];
    }

    return <form class="expense-form" onSubmit={save}>
        <label for={key + "-what"}>What was it for?</label>
        <input
            id={key + "-what"}
            placeholder="Dinner at the harbour"
            value={what}
            onInput={lambda (e: any) { what = e.target.value; }}
        />
        <div class="row">
            <div class="grow">
                <label for={key + "-amount"}>Amount</label>
                <input
                    id={key + "-amount"}
                    inputmode="decimal"
                    placeholder="0.00"
                    value={amount}
                    onInput={lambda (e: any) { amount = e.target.value; }}
                />
            </div>
            <div class="grow">
                <label for={key + "-payer"}>Paid by</label>
                <select
                    id={key + "-payer"}
                    value={payer}
                    onChange={lambda (e: any) { payer = e.target.value; }}
                >
                    {[
                        <option value={m.id} selected={m.id == payer}>{m.name}</option>
                        for m in members
                    ]}
                </select>
            </div>
        </div>
        <fieldset>
            <legend>Split</legend>
            <div class="segmented">
                <label class="check"><input
                        type="radio"
                        name={key + "-split"}
                        checked={not exact}
                        onChange={lambda { exact = False; }}
                    />
                    Equally
                </label>
                <label class="check"><input
                        type="radio"
                        name={key + "-split"}
                        checked={exact}
                        onChange={lambda { exact = True; }}
                    />
                    Exact amounts
                </label>
            </div>
        </fieldset>
        <fieldset>
            <legend>Shared by</legend>
            {[
                <div class="check">
                    <input
                        id={key + "-share-" + m.id}
                        type="checkbox"
                        checked={m.id in picked}
                        onChange={lambda (e: any) { toggle(m.id, e.target.checked); }}
                    />
                    <label class="name" for={key + "-share-" + m.id}>{m.name}</label>
                    {<input
                        class="exact"
                        inputmode="decimal"
                        placeholder="0.00"
                        aria-label={"Share for " + m.name}
                        value={amounts.get(m.id, "")}
                        onInput={lambda (e: any) { amounts = {**amounts, m.id: e.target.value}; }}
                    />
                        if exact and m.id in picked
                        else <span class="amount muted">
                            {show_cents(equal[m.id]) if m.id in equal else ""}
                        </span>}
                </div>
                for m in members
            ]}
            <p class="hint">{summary}</p>
        </fieldset>
        <p class="error" role="alert">{problem}</p>
        <div class="actions">
            <button type="submit" disabled={busy}>
                {"Save changes" if start is not None else "Add expense"}
            </button>
            <button type="button" class="ghost" onClick={lambda { cancel(); }}>Cancel</button>
        </div>
    </form>;
}
