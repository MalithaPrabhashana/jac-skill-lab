impl me -> str {
    return display_name(person_of(caller()));
}

impl set_email(email: str) -> str {
    address = email.strip().lower();
    parts = address.split("@");
    if len(parts) != 2 or parts[0] == "" or "." not in parts[1] or " " in address {
        raise RemoteRejected(detail="that isn't an email address");
    }
    return claim_email(caller(), address);
}

impl my_trips -> list[TripCard] {
    cards = [TripCard(id=jid(t), name=t.name, currency=t.currency) for t in trips_of(caller())];
    return sorted(cards, key=lambda (c: TripCard) -> str { c.name });
}

impl create_trip(name: str, currency: str) -> TripCard {
    clean = name.strip();
    if clean == "" or len(clean) > 60 {
        raise RemoteRejected(detail="a trip needs a name of 1 to 60 characters");
    }
    cur = currency.strip().upper();
    if len(cur) != 3 or not cur.isalpha() {
        raise RemoteRejected(detail="the currency is a three-letter code, such as EUR");
    }
    t = new_trip(caller(), clean, cur);
    return TripCard(id=jid(t), name=t.name, currency=t.currency);
}

impl join_trip(code: str) -> TripCard {
    t = join_by_code(caller(), code);
    return TripCard(id=jid(t), name=t.name, currency=t.currency);
}

impl trip_view(trip_id: str) -> TripView {
    t = trip_for(caller(), trip_id);
    rows = [MemberRow(user=p.user, name=display_name(p)) for p in members_of(t)];
    return TripView(id=jid(t), name=t.name, currency=t.currency, code=t.code, members=rows);
}

impl leave_trip(trip_id: str) {
    t = trip_for(caller(), trip_id);
    drop_membership(caller(), t);
}

impl expense_row(t: Trip, e: Expense) -> ExpenseRow {
    shares = [ShareRow(user=u, name=name_of(t, u), cents=c) for (u, c) in sorted(e.shares.items())];
    return ExpenseRow(
        id=jid(e),
        kind=e.kind,
        what=e.what,
        cents=e.cents,
        payer=e.payer,
        payer_name=name_of(t, e.payer),
        shares=shares,
        when=e.when,
    );
}

impl expenses_of_trip(trip_id: str) -> list[ExpenseRow] {
    t = trip_for(caller(), trip_id);
    rows = [expense_row(t, e) for e in expenses_of(t)];
    return sorted(rows, key=lambda (r: ExpenseRow) -> int { -r.when });
}

impl save_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    sharers: list[str],
    exact: dict[str, str],
) -> ExpenseRow {
    t = trip_for(caller(), trip_id);
    clean = what.strip();
    if clean == "" or len(clean) > 80 {
        raise RemoteRejected(detail="an expense needs a description of 1 to 80 characters");
    }
    try {
        cents = parse_amount(amount);
        people = sharers if len(exact) == 0 else list(exact.keys());
        amounts = {k: parse_amount(v) for (k, v) in exact.items()};
        shares = shares_for(cents, people, amounts);
    } except ValueError as err {
        raise RemoteRejected(detail=str(err));
    }
    members = member_users(t);
    if payer not in members or any([u not in members for u in shares.keys()]) {
        raise RemoteRejected(
            detail="the payer and the people who share it must be members of the trip"
        );
    }
    if expense_id == "" {
        e = add_expense(t, clean, cents, payer, shares);
    } else {
        e = expense_of(t, expense_id);
        if e.kind != "expense" {
            raise RemoteRejected(detail="a payment is removed, not changed");
        }
        e.what = clean;
        e.cents = cents;
        e.payer = payer;
        e.shares = shares;
    }
    return expense_row(t, e);
}

impl delete_expense(trip_id: str, expense_id: str) {
    t = trip_for(caller(), trip_id);
    remove_expense(t, expense_id);
}

impl balances_of_trip(trip_id: str) -> list[BalanceRow] {
    t = trip_for(caller(), trip_id);
    bal = balances_of(t);
    parts = breakdown_of(t);
    rows = [
        BalanceRow(
            user=p.user,
            name=display_name(p),
            paid=parts[p.user][0],
            owed=parts[p.user][1],
            payments=parts[p.user][2],
            balance=bal.get(p.user, 0),
        )
        for p in members_of(t)
    ];
    return sorted(rows, key=lambda (r: BalanceRow) -> str { r.name });
}

impl settle_up(trip_id: str) -> list[PaymentRow] {
    t = trip_for(caller(), trip_id);
    plan = settle(balances_of(t));
    return [
        PaymentRow(payer=a, payer_name=name_of(t, a), payee=b, payee_name=name_of(t, b), cents=c)
        for (a, b, c) in plan
    ];
}

impl record_payment(trip_id: str, payer: str, payee: str, amount: str) -> ExpenseRow {
    t = trip_for(caller(), trip_id);
    try {
        cents = parse_amount(amount);
    } except ValueError as err {
        raise RemoteRejected(detail=str(err));
    }
    e = add_payment(t, payer, payee, cents);
    return expense_row(t, e);
}

impl my_reminders -> list[ReminderRow] {
    return [ReminderRow(id=tid, text=text, trip_id=tid) for (tid, text) in notes_of(caller())];
}

impl dismiss_reminder(trip_id: str) {
    t = trip_for(caller(), trip_id);
    dismiss(caller(), t);
}
