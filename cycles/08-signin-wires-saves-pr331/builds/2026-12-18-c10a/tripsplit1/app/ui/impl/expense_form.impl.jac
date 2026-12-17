impl ExpenseForm(
    trip_id: str,
    members: list[MemberView],
    me: str,
    start: ExpenseView | None,
    onDone: Callable[[], Coroutine[any, any, None]],
    onCancel: Callable[[], None],
) -> JsxElement {
    has what: str = start.what if start is not None else "",
        amount: str = fmt_cents(start.cents) if start is not None else "",
        payer: str = start.payer if start is not None else me,
        chosen: list[str] = [s.person for s in start.shares]
            if start is not None
            else [m.id for m in members],
        exact_mode: bool = start is not None and start.split == "exact",
        exact: dict[str, str] = {s.person: fmt_cents(s.cents) for s in start.shares}
            if start is not None
            else {},
        said: str = "",
        busy: bool = False;

    total = cents_or(amount, -1);
    picked = [m for m in members if m.id in chosen];
    equal_by = {m.id: c for (m, c) in zip(picked, split_equal(total, len(picked)))}
        if total > 0 and picked
        else {};
    assigned = sum([cents_or(exact.get(m.id, ""), 0) for m in picked]);
    left = total - assigned if total > 0 else 0;
    field = "x-" + (start.id if start is not None else "new");

    async def save(e: any) {
        e.preventDefault();
        if what.strip() == "" {
            said = "Say what the expense was for.";
            return;
        }
        if cents_or(amount, -1) <= 0 {
            said = "Enter an amount, such as 12.50.";
            return;
        }
        sharers = [m.id for m in members if m.id in chosen];
        if not sharers {
            said = "Pick at least one person to share it.";
            return;
        }
        given = [exact.get(s, "") for s in sharers] if exact_mode else [];
        said = "";
        busy = True;
        try {
            if start is not None {
                await edit_expense(start.id, what, amount, payer, sharers, given);
            } else {
                await add_expense(trip_id, what, amount, payer, sharers, given);
                what = "";
                amount = "";
                exact = {};
                chosen = [m.id for m in members];
                exact_mode = False;
            }
            busy = False;
            await onDone();
        } except RemoteError as err {
            busy = False;
            said = err.detail;
        }
    }

    return <form class="stack" onSubmit={save}>
        <label for={field + "-what"}>What was it for?</label>
        <input
            id={field + "-what"}
            maxlength="120"
            placeholder="Dinner at the harbour"
            value={what}
            onInput={lambda (e: any) { what = e.target.value; }}
        />
        <label for={field + "-amount"}>Amount</label>
        <input
            id={field + "-amount"}
            inputmode="decimal"
            placeholder="0.00"
            value={amount}
            onInput={lambda (e: any) { amount = e.target.value; }}
        />
        <label for={field + "-payer"}>Paid by</label>
        <select
            id={field + "-payer"}
            value={payer}
            onChange={lambda (e: any) { payer = e.target.value; }}
        >
            {[
                <option value={m.id}>{m.email + (" (you)" if m.me else "")}</option>
                for m in members
            ]}
        </select>
        <span class="label-like"><strong class="small">Shared by</strong></span>
        <div class="toggle" role="group" aria-label="How to share it">
            <button
                type="button"
                class={"small on" if not exact_mode else "small"}
                aria-pressed={"false" if exact_mode else "true"}
                onClick={lambda { exact_mode = False; }}
            >
                Equally
            </button>
            <button
                type="button"
                class={"small on" if exact_mode else "small"}
                aria-pressed={"true" if exact_mode else "false"}
                onClick={lambda { exact_mode = True; }}
            >
                Exact amounts
            </button>
        </div>
        <div class="shares">
            {[
                <div class="share-row">
                    <input
                        type="checkbox"
                        id={field + "-share-" + m.id}
                        checked={m.id in chosen}
                        onChange={lambda (e: any) { chosen = chosen + [m.id] if e.target.checked else [c for c in chosen if c != m.id]; }}
                    />
                    <label for={field + "-share-" + m.id} class="plain">
                        {m.email + (" (you)" if m.me else "")}
                    </label>
                    {(
                        <input
                            type="text"
                            inputmode="decimal"
                            aria-label={"Share of " + m.email}
                            placeholder="0.00"
                            disabled={m.id not in chosen}
                            value={exact.get(m.id, "")}
                            onInput={lambda (e: any) { exact = {**exact, m.id: e.target.value}; }}
                        />
                            if exact_mode
                            else <span class="amount muted">
                                {fmt_cents(equal_by[m.id]) if m.id in equal_by else "—"}
                            </span>
                    )}
                </div>
                for m in members
            ]}
        </div>
        <p class={"small " + ("muted" if left == 0 else "error")}>
            {(
                ""
                    if not exact_mode or total <= 0
                    else "The shares add up to the amount."
                        if left == 0
                        else f"{fmt_cents(left)} left to share."
                            if left > 0
                            else f"{fmt_cents(-left)} more than the amount."
            )}
        </p>
        <p class="error" role="alert">{said}</p>
        <div class="row">
            <button type="submit" class="primary" disabled={busy}>
                {"Save changes" if start is not None else "Add expense"}
            </button>
            <button type="button" onClick={lambda { onCancel(); }}>Cancel</button>
        </div>
    </form>;
}
