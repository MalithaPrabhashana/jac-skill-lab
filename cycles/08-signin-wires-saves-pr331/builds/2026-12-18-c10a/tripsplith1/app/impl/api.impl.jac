impl trip_row(t: Trip) -> TripRow {
    return TripRow(
        id=jid(t), name=t.name, currency=t.currency, code=t.code, members=len(members_of(t))
    );
}

impl fresh_code -> str {
    alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    return "".join(random.choices(alphabet, k=8));
}

impl read_amount(text: str) -> int {
    try {
        return parse_cents(text);
    } except ValueError as bad {
        raise RemoteRejected(detail=str(bad));
    }
}

impl member_by_id(trip: Trip, mid: str) -> Person {
    for p in members_of(trip) {
        if jid(p) == mid {
            return p;
        }
    }
    raise RemoteRejected(detail="Only members of this trip can pay or share an expense.");
}

impl expense_line(e: Expense) -> ExpenseLine {
    payer = payer_of(e);
    lines: list[ShareLine] = [];
    for s in shares_of(e) {
        who = share_of(s);
        lines.append(ShareLine(id=jid(who), name=who.name, cents=s.cents, text=fmt_cents(s.cents)));
    }
    return ExpenseLine(
        id=jid(e),
        what=e.what,
        cents=e.cents,
        text=fmt_cents(e.cents),
        payer_id=jid(payer),
        payer=payer.name,
        when=time.strftime("%d %b %Y", time.localtime(e.when)),
        equal=e.equal,
        payment=e.payment,
        shares=lines,
    );
}

impl member_line(p: Person, trip: Trip) -> MemberLine {
    net = balance_in(p, trip);
    status = "settled up"
        if net == 0
        else ("is owed " + fmt_cents(net)) if net > 0 else ("owes " + fmt_cents(-net));
    return MemberLine(
        id=jid(p),
        name=p.name,
        paid=fmt_cents(paid_in(p, trip)),
        owed=fmt_cents(owed_in(p, trip)),
        balance=fmt_cents(net),
        status=status,
    );
}

impl ensure_me(name: str) -> Profile {
    who = name if name != "" else caller();
    person = my_person(who);
    return Profile(name=person.name);
}

impl my_trips -> list[TripRow] {
    me = me_now();
    rows: list[TripRow] = [];
    for t in trips_of(me) {
        rows.append(trip_row(t));
    }
    return rows;
}

impl create_trip(name: str, currency: str) -> TripRow {
    me = me_now();
    clean = name.strip();
    cur = currency.strip().upper();
    if clean == "" {
        raise RemoteRejected(detail="A trip needs a name.");
    }
    if len(cur) != 3 or not cur.isalpha() {
        raise RemoteRejected(detail="A currency is a three-letter code, such as EUR.");
    }
    made = Trip(name=clean, currency=cur, code=fresh_code());
    me +>:Member:+> made;
    root.shared +>:Listed:+> made;
    return trip_row(made);
}

impl join_trip(code: str) -> TripRow {
    me = me_now();
    want = code.strip().upper();
    found = [root.shared --> [?:Trip, code == want]];
    if not found {
        raise RemoteRejected(detail="No trip has that invite code.");
    }
    trip = found[0];
    if not is_member(trip, me) {
        me +>:Member:+> trip;
    }
    return trip_row(trip);
}

impl trip_page(trip_id: str) -> TripView {
    me = me_now();
    trip = trip_for(me, trip_id);
    people = members_of(trip);
    lines: list[MemberLine] = [];
    balances: list[int] = [];
    for p in people {
        lines.append(member_line(p, trip));
        balances.append(balance_in(p, trip));
    }
    plan: list[Transfer] = settle_plan(balances);
    settle: list[Settlement] = [];
    for t in plan {
        settle.append(
            Settlement(
                payer_id=jid(people[t.payer]),
                payer=people[t.payer].name,
                payee_id=jid(people[t.payee]),
                payee=people[t.payee].name,
                cents=t.cents,
                text=fmt_cents(t.cents),
            ),
        );
    }
    expenses: list[ExpenseLine] = [];
    for e in newest_first(expenses_of(trip)) {
        expenses.append(expense_line(e));
    }
    return TripView(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        mine=jid(me),
        members=lines,
        settle=settle,
        expenses=expenses,
    );
}

impl leave_trip(trip_id: str) -> bool {
    me = me_now();
    trip = trip_for(me, trip_id);
    if balance_in(me, trip) != 0 {
        raise RemoteRejected(detail="Settle your balance in this trip before you leave it.");
    }
    me del ->:Member:-> trip;
    return True;
}

impl save_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    equal: bool,
    shares: dict[str, str],
) -> ExpenseLine {
    me = me_now();
    trip = trip_for(me, trip_id);
    label = what.strip();
    if label == "" {
        raise RemoteRejected(detail="An expense needs a name, such as Dinner.");
    }
    cents = read_amount(amount);
    payer = member_by_id(trip, payer_id);
    chosen: list[Person] = [];
    typed: list[str] = [];
    for p in members_of(trip) {
        mid = jid(p);
        if mid in shares {
            chosen.append(p);
            typed.append(shares[mid]);
        }
    }
    if len(chosen) != len(shares) {
        raise RemoteRejected(detail="Only members of this trip can share an expense.");
    }
    if not chosen {
        raise RemoteRejected(detail="Pick at least one person who shares it.");
    }
    parts: list[int] = [];
    if equal {
        parts = split_equal(cents, len(chosen));
    } else {
        for t in typed {
            if t.strip() == "" {
                raise RemoteRejected(detail="Give each person who shares it an amount.");
            }
            parts.append(read_amount(t));
        }
        if not split_exact_ok(cents, parts) {
            raise RemoteRejected(
                detail=f"The shares add up to {fmt_cents(sum(parts))}, not {fmt_cents(cents)}."
            );
        }
    }
    existing: Expense | None = None;
    if expense_id != "" {
        found: Expense = expense_for(trip, expense_id);
        if found.payment {
            raise RemoteRejected(
                detail="A payment is recorded, not changed: delete it and record it again."
            );
        }
        existing = found;
    }
    saved = put_expense(
        trip,
        existing,
        Draft(what=label, cents=cents, payer=payer, sharers=chosen, parts=parts, equal=equal),
    );
    return expense_line(saved);
}

impl delete_expense(trip_id: str, expense_id: str) -> bool {
    me = me_now();
    trip = trip_for(me, trip_id);
    drop_expense(expense_for(trip, expense_id));
    return True;
}

impl record_payment(trip_id: str, payer_id: str, payee_id: str, amount: str) -> ExpenseLine {
    me = me_now();
    trip = trip_for(me, trip_id);
    cents = read_amount(amount);
    payer = member_by_id(trip, payer_id);
    payee = member_by_id(trip, payee_id);
    if jid(payer) == jid(payee) {
        raise RemoteRejected(detail="A payment goes from one person to another.");
    }
    saved = put_expense(
        trip,
        None,
        Draft(
            what="Payment",
            cents=cents,
            payer=payer,
            sharers=[payee],
            parts=[cents],
            equal=False,
            payment=True,
        ),
    );
    return expense_line(saved);
}

impl my_reminders -> list[NoticeLine] {
    me = me_now();
    lines: list[NoticeLine] = [];
    for r in [me ->:Notice:->] {
        lines.append(NoticeLine(id=jid(r), text=r.text));
    }
    return lines;
}

impl dismiss_reminder(notice_id: str) -> bool {
    me = me_now();
    found = [r for r in [me ->:Notice:->] if jid(r) == notice_id];
    if not found {
        raise RemoteRejected(detail="That reminder is not yours.");
    }
    remove(found[0]);
    return True;
}
