impl now_us -> int {
    return int(time.time() * 1000000);
}

impl account_named(who: str) -> Account {
    found = [root.shared --> [?:Account, username == who]];
    if found {
        return found[0];
    }
    return root.shared ++> Account(username=who);
}

impl trip_named(trip_id: str) -> Trip {
    found = jobj(trip_id);
    if not isinstance(found, Trip) {
        raise ValueError("That trip is not there any more.");
    }
    return found;
}

impl expense_named(expense_id: str) -> Expense {
    found = jobj(expense_id);
    if not isinstance(found, Expense) {
        raise ValueError("That expense is not there any more.");
    }
    return found;
}

impl trip_of(e: Expense) -> Trip {
    return [e <-:Holds:<-][0];
}

impl members_of(trip: Trip) -> list[str] {
    return sorted([a.username for a in [trip ->:Member:->]]);
}

impl require_member(trip: Trip, who: str) {
    if who not in members_of(trip) {
        raise PermissionError("You are not a member of this trip.");
    }
}

impl lines_of(trip: Trip) -> list[Line] {
    lines: list[Line] = [];
    for e in [trip ->:Holds:->] {
        lines.append(
            Line(
                payer=e.payer,
                cents=e.cents,
                users=e.share_users,
                amounts=e.share_cents,
                payment=False,
            ),
        );
    }
    for p in [trip ->:Recorded:->] {
        lines.append(
            Line(payer=p.payer, cents=p.cents, users=[p.payee], amounts=[p.cents], payment=True)
        );
    }
    return lines;
}

impl balance_of(trip: Trip, who: str) -> int {
    for row in books_of(trip) {
        if row.user == who {
            return row.balance;
        }
    }
    return 0;
}

impl new_code -> str {
    return "".join([choice(letters) for _ in range(8)]);
}

impl make_trip(who: str, name: str, currency: str) -> str {
    title = name.strip();
    if title == "" or len(title) > 60 {
        raise ValueError("Give the trip a name of up to 60 characters.");
    }
    money_code = currency.strip().upper();
    if len(money_code) != 3 or not money_code.isalpha() {
        raise ValueError("The currency is three letters, such as EUR or USD.");
    }
    invite = new_code();
    while len([root.shared --> [?:Trip, code == invite]]) > 0 {
        invite = new_code();
    }
    trip = root.shared ++> Trip(name=title, currency=money_code, code=invite);
    trip +>:Member:+> account_named(who);
    return jid(trip);
}

impl join_by_code(who: str, invite: str) -> str {
    key = invite.strip().upper();
    found = [root.shared --> [?:Trip, code == key]];
    if not found {
        raise ValueError("No trip has that invite code.");
    }
    trip = found[0];
    if who in members_of(trip) {
        raise ValueError("You are already in this trip.");
    }
    if len(people_of(trip)) >= max_people {
        raise ValueError(
            f"A trip holds at most {max_people} people, counting those who have left."
        );
    }
    trip +>:Member:+> account_named(who);
    return jid(trip);
}

impl trips_of(who: str) -> list[Trip] {
    return [t for t in [root.shared --> [?:Trip]] if who in members_of(t)];
}

impl leave_trip_for(who: str, trip_id: str) {
    trip = trip_named(trip_id);
    require_member(trip, who);
    if balance_of(trip, who) != 0 {
        raise ValueError("You can leave a trip once your balance in it is zero.");
    }
    acct = account_named(who);
    trip del ->:Member:-> acct;
}

impl expense_plan(
    trip: Trip,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> tuple[str, int, list[Share]] {
    title = what.strip();
    if title == "" {
        raise ValueError("Say what the expense was for.");
    }
    members = members_of(trip);
    if payer not in members {
        raise ValueError("Who paid must be a member of this trip.");
    }
    cents = parse_cents(amount);
    shares = plan_shares(cents, mode, among, exact, members);
    return (title, cents, shares);
}

impl make_expense(
    who: str,
    trip_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> str {
    trip = trip_named(trip_id);
    require_member(trip, who);
    (title, cents, shares) = expense_plan(trip, what, amount, payer, mode, among, exact);
    e = trip +>:Holds:+> Expense(
        what=title,
        cents=cents,
        payer=payer,
        share_users=[s.user for s in shares],
        share_cents=[s.cents for s in shares],
        exact=(mode == "exact"),
        stamp=now_us(),
    );
    return jid(e);
}

impl change_expense(
    who: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> str {
    e = expense_named(expense_id);
    trip = trip_of(e);
    require_member(trip, who);
    (title, cents, shares) = expense_plan(trip, what, amount, payer, mode, among, exact);
    e.what = title;
    e.cents = cents;
    e.payer = payer;
    e.share_users = [s.user for s in shares];
    e.share_cents = [s.cents for s in shares];
    e.exact = (mode == "exact");
    return jid(e);
}

impl drop_expense(who: str, expense_id: str) {
    e = expense_named(expense_id);
    require_member(trip_of(e), who);
    remove(e);
}

impl expense_row(e: Expense) -> ExpenseRow {
    parts = [
        f"{e.share_users[k]} {format_cents(e.share_cents[k])}"
        for k in range(len(e.share_users))
    ];
    return ExpenseRow(
        id=jid(e),
        what=e.what,
        amount=format_cents(e.cents),
        cents=e.cents,
        payer=e.payer,
        shares=", ".join(parts),
        users=e.share_users,
        amounts=[format_cents(c) for c in e.share_cents],
        exact=e.exact,
        stamp=e.stamp,
    );
}

impl view_for(trip_id: str, who: str) -> TripView {
    trip = trip_named(trip_id);
    require_member(trip, who);
    newest = sorted([e for e in [trip ->:Holds:->]], key=lambda (e: Expense) -> int { -e.stamp });
    members = members_of(trip);
    people = people_of(trip);
    rows = books_of(trip);
    plan = fewest_payments(people, [r.balance for r in rows]);
    recorded = sorted(
        [p for p in [trip ->:Recorded:->]], key=lambda (p: Payment) -> int { -p.stamp }
    );
    return TripView(
        ok=True,
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        members=members,
        expenses=[expense_row(e) for e in newest],
        rows=[member_row(r, r.user in members) for r in rows],
        settle=[
            TransferRow(payer=t.payer, payee=t.payee, amount=format_cents(t.cents), cents=t.cents)
            for t in plan
        ],
        payments=[payment_row(p) for p in recorded],
        mine=signed(balance_of(trip, who)),
        mine_cents=balance_of(trip, who),
    );
}

impl my_trips -> list[TripCard] {
    who = caller();
    return [TripCard(id=jid(t), name=t.name, currency=t.currency) for t in trips_of(who)];
}

impl create_trip(name: str, currency: str) -> Outcome {
    who = caller();
    try {
        with guard {
            made = make_trip(who, name, currency);
        }
        return Outcome(ok=True, id=made);
    } except ValueError as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl join_trip(invite: str) -> Outcome {
    who = caller();
    try {
        with guard {
            joined = join_by_code(who, invite);
        }
        return Outcome(ok=True, id=joined);
    } except ValueError as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl trip_view(trip_id: str) -> TripView {
    who = caller();
    try {
        return view_for(trip_id, who);
    } except (ValueError, PermissionError) as e {
        return TripView(ok=False, message=str(e));
    }
}

impl leave_trip(trip_id: str) -> Outcome {
    who = caller();
    try {
        with guard {
            leave_trip_for(who, trip_id);
        }
        return Outcome(ok=True);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl add_expense(
    trip_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> Outcome {
    who = caller();
    try {
        with guard {
            made = make_expense(who, trip_id, what, amount, payer, mode, among, exact);
        }
        return Outcome(ok=True, id=made);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl edit_expense(
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> Outcome {
    who = caller();
    try {
        with guard {
            changed = change_expense(who, expense_id, what, amount, payer, mode, among, exact);
        }
        return Outcome(ok=True, id=changed);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl delete_expense(expense_id: str) -> Outcome {
    who = caller();
    try {
        with guard {
            drop_expense(who, expense_id);
        }
        return Outcome(ok=True);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl signed(cents: int) -> str {
    if cents > 0 {
        return "+" + format_cents(cents);
    }
    return format_cents(cents);
}

impl member_row(r: Row, current: bool) -> MemberRow {
    return MemberRow(
        user=r.user if current else f"{r.user} (left)",
        paid=format_cents(r.paid),
        owes=format_cents(r.owes),
        payments=signed(r.sent - r.got),
        balance=signed(r.balance),
        cents=r.balance,
    );
}

impl payment_row(p: Payment) -> PaymentRow {
    return PaymentRow(
        id=jid(p), payer=p.payer, payee=p.payee, amount=format_cents(p.cents), stamp=p.stamp
    );
}

impl make_payment(who: str, trip_id: str, payer: str, payee: str, amount: str) -> str {
    trip = trip_named(trip_id);
    require_member(trip, who);
    members = people_of(trip);
    if payer not in members or payee not in members {
        raise ValueError("Both people must be members of this trip.");
    }
    if payer == payee {
        raise ValueError("A payment needs two different people.");
    }
    cents = parse_cents(amount);
    if cents <= 0 {
        raise ValueError("The payment must be more than zero.");
    }
    p = trip +>:Recorded:+> Payment(payer=payer, payee=payee, cents=cents, stamp=now_us());
    return jid(p);
}

impl record_payment(trip_id: str, payer: str, payee: str, amount: str) -> Outcome {
    who = caller();
    try {
        with guard {
            made = make_payment(who, trip_id, payer, payee, amount);
        }
        return Outcome(ok=True, id=made);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}

impl books_of(trip: Trip) -> list[Row] {
    return books(people_of(trip), lines_of(trip));
}

impl people_of(trip: Trip) -> list[str] {
    names: set[str] = set(members_of(trip));
    for e in [trip ->:Holds:->] {
        names.add(e.payer);
        for u in e.share_users {
            names.add(u);
        }
    }
    for p in [trip ->:Recorded:->] {
        names.add(p.payer);
        names.add(p.payee);
    }
    return sorted(names);
}
