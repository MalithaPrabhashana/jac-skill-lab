impl random_code -> str {
    alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    return "".join([random.choice(alphabet) for _ in range(8)]);
}

impl find_by_code(wanted: str) -> Trip | None {
    found = [root.shared --> [?:Trip, code == wanted]];
    return found[0] if found else None;
}

impl invite_code -> str {
    code = random_code();
    while find_by_code(code) is not None {
        code = random_code();
    }
    return code;
}

impl member_of(trip: Trip, who_is: str) -> Member | None {
    found = [trip ->:Has:-> [?:Member, username == who_is]];
    return found[0] if found else None;
}

impl active_member_of(trip: Trip, who_is: str) -> Member | None {
    found = [trip ->:Has:-> [?:Member, username == who_is, active == True]];
    return found[0] if found else None;
}

impl all_members(trip: Trip) -> list[Member] {
    found = [trip ->:Has:-> [?:Member]];
    return sorted(found, key=lambda (m: Member) -> str { m.username });
}

impl active_members(trip: Trip) -> list[Member] {
    found = [m for m in all_members(trip) if m.active];
    return found;
}

impl roster_of(trip: Trip) -> dict[str, Member] {
    roster: dict[str, Member] = {};
    for m in active_members(trip) {
        roster[m.username] = m;
    }
    return roster;
}

impl trip_for(who_is: str, id: str) -> Trip {
    found = jobj(id);
    if not isinstance(found, Trip) or active_member_of(found, who_is) is None {
        raise RemoteRejected(detail="No trip you are a member of has that id.");
    }
    return found;
}

impl trip_row(trip: Trip) -> TripRow {
    return TripRow(
        id=jid(trip), name=trip.name, currency=trip.currency, members=len(active_members(trip))
    );
}

impl trips_of(who_is: str) -> list[TripRow] {
    rows = [
        trip_row(t)
        for t in [root.shared --> [?:Trip]]
        if active_member_of(t, who_is) is not None
    ];
    return sorted(rows, key=lambda (r: TripRow) -> str { r.name.lower() });
}

impl expenses_of(trip: Trip) -> list[Expense] {
    found = [trip ->:Holds:-> [?:Expense]];
    return sorted(found, key=lambda (e: Expense) -> float { -e.at });
}

impl expense_in(trip: Trip, expense_id: str) -> Expense {
    found = [e for e in expenses_of(trip) if jid(e) == expense_id];
    if not found {
        raise RemoteRejected(detail="No expense in this trip has that id.");
    }
    return found[0];
}

impl entries_of(trip: Trip) -> list[Entry] {
    out: list[Entry] = [];
    for e in expenses_of(trip) {
        payer = [e ->:Payer:->][0];
        shares: dict[str, int] = {};
        for s in [edge e ->:Share:->] {
            target: Member = [s -->][0];
            shares[target.username] = s.cents;
        }
        out.append(Entry(payer=payer.username, amount=e.cents, shares=shares));
    }
    return out;
}

impl balances_of(trip: Trip) -> dict[str, int] {
    users = [m.username for m in all_members(trip)];
    return balances(users, entries_of(trip));
}

impl balance_of(trip: Trip, who_is: str) -> int {
    return balances_of(trip).get(who_is, 0);
}

impl balance_rows(trip: Trip) -> list[BalanceRow] {
    paid: dict[str, int] = {};
    owed: dict[str, int] = {};
    for e in entries_of(trip) {
        paid[e.payer] = paid.get(e.payer, 0) + e.amount;
        for (u, c) in e.shares.items() {
            owed[u] = owed.get(u, 0) + c;
        }
    }
    rows: list[BalanceRow] = [];
    for m in active_members(trip) {
        p = paid.get(m.username, 0);
        o = owed.get(m.username, 0);
        rows.append(BalanceRow(username=m.username, paid=p, owed=o, balance=p - o));
    }
    return rows;
}

impl expense_row(e: Expense) -> ExpenseRow {
    payer: Member = [e ->:Payer:->][0];
    shares: list[ShareRow] = [];
    for s in [edge e ->:Share:->] {
        target: Member = [s -->][0];
        shares.append(ShareRow(username=target.username, cents=s.cents));
    }
    return ExpenseRow(
        id=jid(e),
        what=e.what,
        cents=e.cents,
        payer=payer.username,
        kind=e.kind,
        at=e.at,
        shares=shares,
    );
}

impl parse_amount(text: str) -> int {
    cents = 0;
    try {
        cents = parse_cents(text);
    } except ValueError as err {
        raise RemoteRejected(detail=str(err));
    }
    if cents <= 0 {
        raise RemoteRejected(detail="An amount is more than zero.");
    }
    return cents;
}

impl record(
    trip: Trip, what: str, amount: str, payer: str, among: list[str], exact: list[str], kind: str
) -> Expense {
    title = what.strip();
    if title == "" or len(title) > 80 {
        raise RemoteRejected(detail="An expense needs a description of 1 to 80 characters.");
    }
    cents = parse_amount(amount);
    roster = roster_of(trip);
    if payer not in roster {
        raise RemoteRejected(detail="Choose who paid from the members of this trip.");
    }
    if len(among) == 0 or len(set(among)) != len(among) {
        raise RemoteRejected(detail="Choose each person who shares it, once.");
    }
    for u in among {
        if u not in roster {
            raise RemoteRejected(detail="Everyone sharing it must be a member of this trip.");
        }
    }
    shares: dict[str, int] = {};
    if len(exact) == 0 {
        shares = split_equal(cents, among);
    } else {
        if len(exact) != len(among) {
            raise RemoteRejected(detail="Give one amount for each person sharing it.");
        }
        for i in range(len(among)) {
            shares[among[i]] = parse_amount(exact[i]);
        }
        problem = exact_problem(cents, shares);
        if problem != "" {
            raise RemoteRejected(detail=problem);
        }
    }
    expense = trip +>:Holds:+> Expense(what=title, cents=cents, at=time.time(), kind=kind);
    expense +>:Payer:+> roster[payer];
    for u in shares.keys() {
        expense +>:Share(cents=shares[u]):+> roster[u];
    }
    return expense;
}

impl my_trips -> list[TripRow] {
    return trips_of(caller());
}

impl create_trip(name: str, currency: str) -> TripRow {
    title = name.strip();
    cur = currency.strip().upper();
    if title == "" or len(title) > 60 {
        raise RemoteRejected(detail="A trip needs a name of 1 to 60 characters.");
    }
    if len(cur) != 3 or not cur.isalpha() {
        raise RemoteRejected(detail="The currency is a three-letter code, such as EUR.");
    }
    trip = root.shared ++> Trip(name=title, currency=cur, code=invite_code());
    trip +>:Has:+> Member(username=caller());
    return trip_row(trip);
}

impl join_trip(code: str) -> TripRow {
    trip = find_by_code(code.strip().upper());
    if trip is None {
        raise RemoteRejected(detail="No trip has that invite code.");
    }
    me = caller();
    member = member_of(trip, me);
    if member is None {
        trip +>:Has:+> Member(username=me);
    } elif not member.active {
        member.active = True;
    }
    return trip_row(trip);
}

impl trip_detail(id: str) -> TripView {
    me = caller();
    trip = trip_for(me, id);
    members = [MemberRow(username=m.username) for m in active_members(trip)];
    rows = [expense_row(e) for e in expenses_of(trip)];
    return TripView(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        me=me,
        members=members,
        expenses=rows,
        balances=balance_rows(trip),
        settle=settle(balances_of(trip)),
        can_leave=balance_of(trip, me) == 0,
    );
}

impl leave_trip(id: str) -> bool {
    me = caller();
    trip = trip_for(me, id);
    if balance_of(trip, me) != 0 {
        raise RemoteRejected(detail="You can leave a trip only when your balance in it is zero.");
    }
    member = active_member_of(trip, me);
    if member is None {
        raise RemoteRejected(detail="You are not a member of this trip.");
    }
    member.active = False;
    return True;
}

impl add_expense(
    trip_id: str, what: str, amount: str, payer: str, among: list[str], exact: list[str]
) -> bool {
    trip = trip_for(caller(), trip_id);
    record(trip, what, amount, payer, among, exact, "expense");
    return True;
}

impl edit_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    among: list[str],
    exact: list[str],
) -> bool {
    trip = trip_for(caller(), trip_id);
    old = expense_in(trip, expense_id);
    record(trip, what, amount, payer, among, exact, old.kind);
    remove(old);
    return True;
}

impl delete_expense(trip_id: str, expense_id: str) -> bool {
    trip = trip_for(caller(), trip_id);
    remove(expense_in(trip, expense_id));
    return True;
}

impl record_payment(trip_id: str, payer: str, payee: str, amount: str) -> bool {
    trip = trip_for(caller(), trip_id);
    if payer == payee {
        raise RemoteRejected(detail="A payment goes from one member to another.");
    }
    record(trip, "Payment", amount, payer, [payee], [], "payment");
    return True;
}

impl owes_enough(cents: int) -> bool {
    return cents > 2000;
}

impl reminder_text(trip_name: str, cents: int) -> str {
    return f"You owe {cents_text(cents)} in {trip_name}";
}

impl reminders_of(who_is: str) -> list[Reminder] {
    return [r for r in [root.shared --> [?:Reminder]] if r.user == who_is];
}

impl refresh_reminders {
    all_trips = [root.shared --> [?:Trip]];
    for t in all_trips {
        tid = jid(t);
        for row in balance_rows(t) {
            owes = -row.balance;
            found = [
                r
                for r in [root.shared --> [?:Reminder]]
                if r.user == row.username and r.trip_id == tid
            ];
            if owes_enough(owes) {
                text = reminder_text(t.name, owes);
                if found {
                    found[0].text = text;
                    found[0].cents = owes;
                } else {
                    root.shared ++> Reminder(user=row.username, trip_id=tid, text=text, cents=owes);
                }
            } else {
                for r in found {
                    remove(r);
                }
            }
        }
    }
}

impl daily_reminders {
    refresh_reminders();
}

impl dismiss_for(who_is: str, id: str) {
    found = [r for r in reminders_of(who_is) if jid(r) == id];
    if not found {
        raise RemoteRejected(detail="No reminder of yours has that id.");
    }
    remove(found[0]);
}

impl my_reminders -> list[NoticeRow] {
    return [NoticeRow(id=jid(r), text=r.text, trip_id=r.trip_id) for r in reminders_of(caller())];
}

impl dismiss_reminder(id: str) -> bool {
    dismiss_for(caller(), id);
    return True;
}
