impl cents_or_none(text: str) -> int {
    try {
        return parse_cents(text);
    } except ValueError {
        return -1;
    }
}

impl shown_shares(members: list[MemberView], chosen: list[str], total: int) -> dict[str, str] {
    picked = [m.id for m in members if m.id in chosen];
    if total < 0 or not picked {
        return {};
    }
    parts = equal_split(total, len(picked));
    return {k: show_cents(c) for (k, c) in zip(picked, parts)};
}

impl assigned(chosen: list[str], exact: dict[str, str]) -> int {
    total = 0;
    for k in chosen {
        c = cents_or_none(exact.get(k, ""));
        if c < 0 {
            return -1;
        }
        total += c;
    }
    return total;
}

impl exact_hint(total: int, given: int) -> str {
    if total < 0 {
        return "Enter the amount first.";
    }
    if given < 0 {
        return "Give each member sharing it an amount such as 12.50.";
    }
    if given == total {
        return "The shares add up to the amount.";
    }
    if given < total {
        return f"{show_cents(total - given)} left to assign.";
    }
    return f"{show_cents(given - total)} too much assigned.";
}

impl ExpenseForm(
    trip_id: str,
    members: list[MemberView],
    me_id: str,
    item: EntryView | None,
    done: Callable[[], None],
) -> JsxElement {
    has what: str = item.what if item is not None else "";
    has amount: str = item.amount if item is not None else "";
    has payer: str = item.payer_id if item is not None else me_id;
    has chosen: list[str] = [s.person_id for s in item.shares]
        if item is not None
        else [m.id for m in members];
    has mode: str = "exact" if item is not None and item.exact else "equal";
    has exact: dict[str, str] = {s.person_id: s.amount for s in item.shares}
        if item is not None and item.exact
        else {};
    has said: str = "";
    has busy: bool = False;

    def toggle(person_id: str) {
        chosen = [x for x in chosen if x != person_id]
            if person_id in chosen
            else chosen + [person_id];
    }

    async def save(e: any) {
        e.preventDefault();
        said = "";
        sharers = [m.id for m in members if m.id in chosen];
        given = {k: exact.get(k, "") for k in sharers} if mode == "exact" else {};
        busy = True;
        try {
            if item is None {
                await add_expense(trip_id, what, amount, payer, sharers, given);
            } else {
                await edit_expense(trip_id, item.id, what, amount, payer, sharers, given);
            }
            busy = False;
            done();
        } except RemoteError as err {
            said = str(err.detail);
            busy = False;
        }
    }

    total = cents_or_none(amount);
    equal = shown_shares(members, chosen, total);
    hint = exact_hint(total, assigned(chosen, exact));
    form_id = "f-" + (item.id if item is not None else "new");

    return <form
        class="card stack"
        onSubmit={save}
        aria-label={"Edit expense" if item is not None else "Add an expense"}
    >
        <h2>{"Edit expense" if item is not None else "Add an expense"}</h2>
        <label class="field">
            <span>What was it for?</span>
            <input
                type="text"
                name="what"
                placeholder="Dinner at the harbour"
                maxlength="120"
                required
                value={what}
                onInput={lambda (e: any) { what = e.target.value; }}
            />
        </label>
        <div class="row">
            <label class="field grow">
                <span>Amount</span>
                <input
                    type="text"
                    name="amount"
                    inputmode="decimal"
                    placeholder="0.00"
                    required
                    value={amount}
                    onInput={lambda (e: any) { amount = e.target.value; }}
                />
            </label>
            <label class="field grow">
                <span>Paid by</span>
                <select
                    name="payer"
                    value={payer}
                    onChange={lambda (e: any) { payer = e.target.value; }}
                >{[<option value={m.id}>{m.name}</option> for m in members]}</select>
            </label>
        </div>
        <fieldset class="stack">
            <legend>Shared by</legend>
            <div class="tabs" role="radiogroup" aria-label="How it is split">
                <button
                    type="button"
                    role="radio"
                    aria-checked={"true" if mode == "equal" else "false"}
                    class={"tab on" if mode == "equal" else "tab"}
                    onClick={lambda { mode = "equal"; }}
                >Equally</button>
                <button
                    type="button"
                    role="radio"
                    aria-checked={"true" if mode == "exact" else "false"}
                    class={"tab on" if mode == "exact" else "tab"}
                    onClick={lambda { mode = "exact"; }}
                >Exact amounts</button>
            </div>
            {[
                <div class="share-row">
                    <input
                        type="checkbox"
                        id={form_id + "-" + m.id}
                        checked={m.id in chosen}
                        onChange={lambda (e: any) { toggle(m.id); }}
                    />
                    <label for={form_id + "-" + m.id} class="who-name">{m.name}</label>
                    {<input
                        type="text"
                        inputmode="decimal"
                        placeholder="0.00"
                        aria-label={"Share of " + m.name}
                        disabled={m.id not in chosen}
                        value={exact.get(m.id, "")}
                        onInput={lambda (e: any) { exact = {**exact, m.id: e.target.value}; }}
                    />
                        if mode == "exact"
                        else <span class="amount muted">{equal.get(m.id, "—")}</span>}
                </div>
                for m in members
            ]}
            {<p class="muted small" aria-live="polite">{hint}</p> if mode == "exact" else None}
        </fieldset>
        <p class="error" role="alert">{said}</p>
        <div class="row">
            <button class="primary" type="submit" disabled={busy}>
                {"Save changes" if item is not None else "Add expense"}
            </button>
            <button type="button" class="ghost" onClick={lambda { done(); }}>Cancel</button>
        </div>
    </form>;
}
