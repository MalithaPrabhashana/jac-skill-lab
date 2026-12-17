impl member_by_id(t: Trip, id: str) -> Person {
    for m in members_of(t) {
        if jid(m) == id {
            return m;
        }
    }
    raise RemoteRejected(detail="Everyone on an expense must be a member of the trip.");
}

impl split_of(t: Trip, d: ExpenseDraft) -> Split {
    what = d.what.strip();
    if what == "" {
        raise RemoteRejected(detail="Say what the expense was for.");
    }
    if len(what) > 80 {
        raise RemoteRejected(detail="Say what it was for in at most 80 characters.");
    }
    total = parse_cents(d.amount);
    if total is None or total <= 0 {
        raise RemoteRejected(
            detail="The amount is a number above zero, with at most two decimals, like 12.50."
        );
    }
    payer = member_by_id(t, d.payer);
    if not d.sharers {
        raise RemoteRejected(detail="Pick at least one member to share the expense.");
    }
    if len(set(d.sharers)) != len(d.sharers) {
        raise RemoteRejected(detail="Each member shares an expense once.");
    }
    order = [jid(m) for m in members_of(t)];
    for id in d.sharers {
        if id not in order {
            raise RemoteRejected(detail="Everyone on an expense must be a member of the trip.");
        }
    }
    if not d.exact {
        sharers = [m for m in members_of(t) if jid(m) in d.sharers];
        shares = list(zip(sharers, split_equal(total, len(sharers))));
        return Split(what=what, cents=total, payer=payer, exact=False, shares=shares);
    }
    if len(d.amounts) != len(d.sharers) {
        raise RemoteRejected(detail="Give an amount for each member who shares the expense.");
    }
    given: dict[str, int] = {};
    for (id, text) in zip(d.sharers, d.amounts) {
        cents = parse_cents(text);
        if cents is None or cents <= 0 {
            raise RemoteRejected(
                detail="Each member's share is a number above zero, with at most two decimals."
            );
        }
        given[id] = cents;
    }
    if sum(given.values()) != total {
        raise RemoteRejected(
            detail=f"The shares add up to {show_cents(sum(given.values()))}, not "
                f"{show_cents(total)}.",
        );
    }
    shares = [(m, given[jid(m)]) for m in members_of(t) if jid(m) in given];
    return Split(what=what, cents=total, payer=payer, exact=True, shares=shares);
}

impl write_split(e: Expense, s: Split) {
    e.what = s.what;
    e.cents = s.cents;
    e.exact = s.exact;
    for old in [e ->:PaidBy:->] {
        e del ->:PaidBy:-> old;
    }
    for old in [e ->:Share:->] {
        e del ->:Share:-> old;
    }
    e +>:PaidBy:+> s.payer;
    for (m, cents) in s.shares {
        e +>:Share(cents=cents):+> m;
    }
}

impl add_expense(p: Person, t: Trip, d: ExpenseDraft) -> Expense {
    s = split_of(t, d);
    e = t +>:Spent:+> Expense(what=s.what, cents=s.cents, made=time.time());
    write_split(e, s);
    return e;
}

impl expense_in(t: Trip, id: str) -> Expense {
    e = jobj(id);
    if not isinstance(e, Expense) or e not in [t ->:Spent:->] {
        raise RemoteRejected(detail="That expense isn't in this trip any more.");
    }
    return e;
}

impl change_expense(p: Person, t: Trip, id: str, d: ExpenseDraft) -> Expense {
    e = expense_in(t, id);
    write_split(e, split_of(t, d));
    return e;
}

impl drop_expense(p: Person, t: Trip, id: str) {
    remove(expense_in(t, id));
}

impl payer_of(e: Expense) -> Person {
    return [e ->:PaidBy:->][0];
}

impl shares_of(e: Expense) -> list[tuple[Person, int]] {
    return [([s -->][?:Person][0], s.cents) for s in [edge e ->:Share:->]];
}

impl expenses_of(t: Trip) -> list[Expense] {
    return sorted([t ->:Spent:->], key=lambda (e: Expense) -> float { -e.made });
}

impl line_of(e: Expense) -> ExpenseLine {
    payer = payer_of(e);
    return ExpenseLine(
        id=jid(e),
        what=e.what,
        cents=e.cents,
        payer=jid(payer),
        payer_name=payer.name,
        made=e.made,
        exact=e.exact,
        shares=[ShareLine(person=jid(m), name=m.name, cents=c) for (m, c) in shares_of(e)],
    );
}

impl Tally.balance -> int {
    return self.paid + self.sent - self.share - self.received;
}

impl add_payment(p: Person, t: Trip, from_id: str, to_id: str, amount: str) -> Payment {
    sender = member_by_id(t, from_id);
    payee = member_by_id(t, to_id);
    if sender == payee {
        raise RemoteRejected(detail="A payment goes from one member to another.");
    }
    cents = parse_cents(amount);
    if cents is None or cents <= 0 {
        raise RemoteRejected(
            detail="The amount is a number above zero, with at most two decimals, like 12.50."
        );
    }
    pay = t +>:Settled:+> Payment(cents=cents, made=time.time());
    pay +>:PaidFrom:+> sender;
    pay +>:PaidTo:+> payee;
    return pay;
}

impl payment_in(t: Trip, id: str) -> Payment {
    pay = jobj(id);
    if not isinstance(pay, Payment) or pay not in [t ->:Settled:->] {
        raise RemoteRejected(detail="That payment isn't in this trip any more.");
    }
    return pay;
}

impl drop_payment(p: Person, t: Trip, id: str) {
    remove(payment_in(t, id));
}

impl payments_of(t: Trip) -> list[Payment] {
    return sorted([t ->:Settled:->], key=lambda (pay: Payment) -> float { -pay.made });
}

impl sender_of(pay: Payment) -> Person {
    return [pay ->:PaidFrom:->][0];
}

impl payee_of(pay: Payment) -> Person {
    return [pay ->:PaidTo:->][0];
}

impl tallies(t: Trip) -> list[Tally] {
    board: dict[str, Tally] = {};
    order: list[Person] = members_of(t);
    for e in [t ->:Spent:->] {
        order.append(payer_of(e));
        order.extend([m for (m, _) in shares_of(e)]);
    }
    for pay in [t ->:Settled:->] {
        order.extend([sender_of(pay), payee_of(pay)]);
    }
    members = members_of(t);
    for m in order {
        if jid(m) not in board {
            board[jid(m)] = Tally(person=m, member=m in members);
        }
    }
    for e in [t ->:Spent:->] {
        board[jid(payer_of(e))].paid += e.cents;
        for (m, cents) in shares_of(e) {
            board[jid(m)].share += cents;
        }
    }
    for pay in [t ->:Settled:->] {
        board[jid(sender_of(pay))].sent += pay.cents;
        board[jid(payee_of(pay))].received += pay.cents;
    }
    return [x for x in board.values() if x.member or x.balance() != 0];
}

impl balance_of(t: Trip, p: Person) -> int {
    for x in tallies(t) {
        if x.person == p {
            return x.balance();
        }
    }
    return 0;
}

impl settle_up(t: Trip) -> list[Transfer] {
    board = tallies(t);
    return [
        Transfer(
            from_id=jid(board[d.debtor].person),
            from_name=board[d.debtor].person.name,
            to_id=jid(board[d.creditor].person),
            to_name=board[d.creditor].person.name,
            cents=d.cents,
        )
        for d in settle([x.balance() for x in board])
    ];
}

impl view_of(p: Person, t: Trip) -> TripView {
    return TripView(
        id=jid(t),
        name=t.name,
        currency=t.currency,
        code=shown_code(t.code),
        members=[MemberLine(id=jid(m), name=m.name, me=m == p) for m in members_of(t)],
        expenses=[line_of(e) for e in expenses_of(t)],
        balances=[
            BalanceLine(
                id=jid(x.person),
                name=x.person.name,
                me=x.person == p,
                member=x.member,
                paid=x.paid,
                share=x.share,
                sent=x.sent,
                received=x.received,
                balance=x.balance(),
            )
            for x in tallies(t)
        ],
        settle=settle_up(t),
        payments=[
            PaymentLine(
                id=jid(pay),
                from_id=jid(sender_of(pay)),
                from_name=sender_of(pay).name,
                to_id=jid(payee_of(pay)),
                to_name=payee_of(pay).name,
                cents=pay.cents,
                made=pay.made,
            )
            for pay in payments_of(t)
        ],
    );
}

impl leave(p: Person, t: Trip) {
    owed = balance_of(t, p);
    if owed != 0 {
        raise RemoteRejected(
            detail=f"You can leave once your balance is 0.00. It is {show_cents(owed)} "
                f"{t.currency}: settle up first.",
        );
    }
    p del ->:Member:-> t;
}

impl trip_view(id: str) -> TripView {
    p = me();
    return view_of(p, trip_for(p, id));
}

impl new_expense(trip: str, draft: ExpenseDraft) -> TripView {
    p = me();
    t = trip_for(p, trip);
    add_expense(p, t, draft);
    return view_of(p, t);
}

impl edit_expense(trip: str, expense: str, draft: ExpenseDraft) -> TripView {
    p = me();
    t = trip_for(p, trip);
    change_expense(p, t, expense, draft);
    return view_of(p, t);
}

impl delete_expense(trip: str, expense: str) -> TripView {
    p = me();
    t = trip_for(p, trip);
    drop_expense(p, t, expense);
    return view_of(p, t);
}

impl record_payment(trip: str, from_id: str, to_id: str, amount: str) -> TripView {
    p = me();
    t = trip_for(p, trip);
    add_payment(p, t, from_id, to_id, amount);
    return view_of(p, t);
}

impl delete_payment(trip: str, payment: str) -> TripView {
    p = me();
    t = trip_for(p, trip);
    drop_payment(p, t, payment);
    return view_of(p, t);
}

impl leave_trip(id: str) {
    p = me();
    leave(p, trip_for(p, id));
}
