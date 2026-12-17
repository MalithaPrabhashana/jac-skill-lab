impl expense_of(who: str, id: str) -> Expense {
    found = jobj(id);
    if isinstance(found, Expense) {
        e: Expense = found;
        holders = [e <-:Holds:<-];
        if holders and is_member(who, holders[0]) {
            return e;
        }
    }
    raise RemoteRejected(detail="no such expense is yours");
}

impl expense_view(e: Expense) -> ExpenseView {
    lines: list[ShareLine] = [];
    for user in sorted(e.shares.keys()) {
        lines.append(ShareLine(user=user, included=True, amount=show_cents(e.shares[user])));
    }
    return ExpenseView(
        id=jid(e),
        title=e.title,
        amount=show_cents(e.cents),
        payer=e.payer,
        split=e.split,
        kind=e.kind,
        shares=lines,
    );
}

impl expenses_of(who: str, trip_id: str) -> list[ExpenseView] {
    trip = trip_of(who, trip_id);
    newest = sorted(
        [trip ->:Holds:-> [?:Expense]], key=lambda (e: Expense) -> int { e.at }, reverse=True
    );
    return [expense_view(e) for e in newest];
}

impl plan_expense(
    trip: Trip, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> tuple[str, int, dict[str, int]] {
    name = title.strip();
    if name == "" {
        raise RemoteRejected(detail="an expense needs a title: what it was for");
    }
    if len(name) > 80 {
        raise RemoteRejected(detail="an expense's title is 80 characters at most");
    }
    try {
        cents = parse_cents(amount);
        shares = plan_shares(cents, split, payer, members_of(trip), lines);
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
    return (name, cents, shares);
}

impl record_expense(
    who: str, trip_id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> str {
    trip = trip_of(who, trip_id);
    (name, cents, shares) = plan_expense(trip, title, amount, payer, split, lines);
    e = trip +>:Holds:+> Expense(
        title=name,
        cents=cents,
        payer=payer,
        split=split,
        kind="expense",
        shares=shares,
        at=time.time_ns(),
    );
    return jid(e);
}

impl revise_expense(
    who: str, id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) {
    e = expense_of(who, id);
    if e.kind != "expense" {
        raise RemoteRejected(detail="a payment is deleted and recorded again, not edited");
    }
    trip = [e <-:Holds:<-][0];
    (name, cents, shares) = plan_expense(trip, title, amount, payer, split, lines);
    e.title = name;
    e.cents = cents;
    e.payer = payer;
    e.split = split;
    e.shares = shares;
}

impl remove_expense(who: str, id: str) {
    remove(expense_of(who, id));
}

impl record_payment(who: str, trip_id: str, payer: str, payee: str, amount: str) -> str {
    trip = trip_of(who, trip_id);
    if payer == payee {
        raise RemoteRejected(detail="a payment goes from one member to another");
    }
    try {
        cents = parse_cents(amount);
        shares = plan_shares(
            cents,
            "exact",
            payer,
            members_of(trip),
            [ShareLine(user=payee, included=True, amount=amount)],
        );
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
    p = trip +>:Holds:+> Expense(
        title=f"{payer} paid {payee}",
        cents=cents,
        payer=payer,
        split="exact",
        kind="payment",
        shares=shares,
        at=time.time_ns(),
    );
    return jid(p);
}
