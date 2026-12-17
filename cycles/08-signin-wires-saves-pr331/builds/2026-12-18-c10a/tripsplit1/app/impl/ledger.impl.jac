impl person_for(user: str) -> Person {
    found = [root.shared --> [?:Person, account == user]];
    if found {
        return found[0];
    }
    return root.shared ++> Person(account=user, email=email_of(user));
}

impl find_trip(user: str, trip_id: str) -> Trip {
    t = jobj(trip_id);
    if not isinstance(t, Trip) {
        raise RemoteRejected(detail="There is no such trip, or you are not a member of it.");
    }
    trip: Trip = t;
    if not [trip ->:Member:-> [?:Person, account == user]] {
        raise RemoteRejected(detail="There is no such trip, or you are not a member of it.");
    }
    return trip;
}

impl members_of(trip: Trip) -> list[Person] {
    edges = sorted([edge trip ->:Member:->], key=lambda (m: Member) -> int { m.seq });
    return [[m -->][0] for m in edges];
}

impl sums_of(trip: Trip) -> dict[str, tuple[int, int]] {
    paid: dict[str, int] = {};
    owes: dict[str, int] = {};
    for x in [trip ->:Spent:->] {
        for p in [x ->:PaidBy:->] {
            paid[p.account] = paid.get(p.account, 0) + x.cents;
        }
        for e in [edge x ->:ShareOf:->] {
            who = [e -->][0].account;
            owes[who] = owes.get(who, 0) + e.cents;
        }
    }
    for pay in [trip ->:Settled:->] {
        for p in [pay ->:PaidFrom:->] {
            paid[p.account] = paid.get(p.account, 0) + pay.cents;
        }
        for p in [pay ->:PaidTo:->] {
            owes[p.account] = owes.get(p.account, 0) + pay.cents;
        }
    }
    return {k: (paid.get(k, 0), owes.get(k, 0)) for k in set(paid.keys()) | set(owes.keys())};
}

impl balance_of(trip: Trip, who: Person) -> int {
    (paid, owes) = sums_of(trip).get(who.account, (0, 0));
    return paid - owes;
}

impl find_payment(user: str, payment_id: str) -> Payment {
    x = jobj(payment_id);
    if not isinstance(x, Payment) {
        raise RemoteRejected(
            detail="There is no such payment, or you are not a member of its trip."
        );
    }
    pay: Payment = x;
    trips = [pay <-:Settled:<-];
    if not trips or not [trips[0] ->:Member:-> [?:Person, account == user]] {
        raise RemoteRejected(
            detail="There is no such payment, or you are not a member of its trip."
        );
    }
    return pay;
}

impl record_payment(user: str, trip_id: str, from_id: str, to_id: str, amount: str) -> Payment {
    try {
        cents = parse_cents(amount);
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
    if cents <= 0 {
        raise RemoteRejected(detail="A payment is more than zero.");
    }
    if from_id == to_id {
        raise RemoteRejected(detail="A payment goes from one member to another.");
    }
    with guard {
        trip = find_trip(user, trip_id);
        payer = member_by_id(trip, from_id);
        payee = member_by_id(trip, to_id);
        trip.entries += 1;
        pay = trip +>:Settled:+> Payment(cents=cents, made=time.time(), seq=trip.entries);
        pay +>:PaidFrom:+> payer;
        pay +>:PaidTo:+> payee;
        return pay;
    }
}

impl drop_payment(user: str, payment_id: str) {
    with guard {
        pay = find_payment(user, payment_id);
        trip = [pay <-:Settled:<-][0];
        current = {p.account for p in [trip ->:Member:->]};
        for p in [pay ->:PaidFrom:->] + [pay ->:PaidTo:->] {
            if p.account not in current {
                raise RemoteRejected(
                    detail=f"{p.email} has left the trip, so this payment can no longer change."
                );
            }
        }
        trip del ->:Settled:-> pay;
    }
}

impl payments_of(trip: Trip) -> list[PaymentView] {
    newest = sorted([trip ->:Settled:->], key=lambda (x: Payment) -> int { -x.seq });
    return [
        PaymentView(
            id=jid(x),
            from_id=jid([x ->:PaidFrom:->][0]),
            from_email=[x ->:PaidFrom:->][0].email,
            to_id=jid([x ->:PaidTo:->][0]),
            to_email=[x ->:PaidTo:->][0].email,
            cents=x.cents,
            made=x.made,
        )
        for x in newest
    ];
}

impl settle_up(trip: Trip) -> list[Transfer] {
    people = members_of(trip);
    sums = sums_of(trip);
    balances = [sums.get(p.account, (0, 0))[0] - sums.get(p.account, (0, 0))[1] for p in people];
    return [
        Transfer(
            from_id=jid(people[a]),
            from_email=people[a].email,
            to_id=jid(people[b]),
            to_email=people[b].email,
            cents=c,
        )
        for (a, b, c) in settle(balances)
    ];
}

impl find_expense(user: str, expense_id: str) -> Expense {
    x = jobj(expense_id);
    if not isinstance(x, Expense) {
        raise RemoteRejected(
            detail="There is no such expense, or you are not a member of its trip."
        );
    }
    expense: Expense = x;
    trips = [expense <-:Spent:<-];
    if not trips or not [trips[0] ->:Member:-> [?:Person, account == user]] {
        raise RemoteRejected(
            detail="There is no such expense, or you are not a member of its trip."
        );
    }
    return expense;
}

impl trip_of_expense(expense: Expense) -> Trip {
    return [expense <-:Spent:<-][0];
}

impl member_by_id(trip: Trip, person_id: str) -> Person {
    for p in members_of(trip) {
        if jid(p) == person_id {
            return p;
        }
    }
    raise RemoteRejected(detail="Only members of the trip can pay or share an expense.");
}

impl shares_for(
    trip: Trip, amount: str, sharers: list[str], exact: list[str]
) -> list[tuple[Person, int]] {
    try {
        total = parse_cents(amount);
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
    if total <= 0 {
        raise RemoteRejected(detail="An expense is more than zero.");
    }
    if len(set(sharers)) != len(sharers) {
        raise RemoteRejected(detail="Each person shares an expense once.");
    }
    for sid in sharers {
        member_by_id(trip, sid);
    }
    people = [p for p in members_of(trip) if jid(p) in sharers];
    try {
        if not exact {
            return list(zip(people, split_equal(total, len(people))));
        }
        if len(exact) != len(sharers) {
            raise RemoteRejected(detail="Give an exact amount for each person who shares it.");
        }
        given: dict[str, int] = {};
        for (sid, text) in zip(sharers, exact) {
            given[sid] = parse_cents(text);
        }
        parts = [given[jid(p)] for p in people];
        check_shares(total, parts);
        return list(zip(people, parts));
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
}

impl fill_expense(expense: Expense, what: str, payer: Person, shares: list[tuple[Person, int]]) {
    for p in [expense ->:PaidBy:->] {
        expense del ->:PaidBy:-> p;
    }
    for p in [expense ->:ShareOf:->] {
        expense del ->:ShareOf:-> p;
    }
    expense.what = what;
    expense.cents = sum([c for (p, c) in shares]);
    expense +>:PaidBy:+> payer;
    for (p, c) in shares {
        expense +>:ShareOf(cents=c):+> p;
    }
}

impl record_expense(
    user: str,
    trip_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharers: list[str],
    exact: list[str],
) -> Expense {
    label = what.strip();
    if label == "" or len(label) > 120 {
        raise RemoteRejected(detail="Say what the expense was for, in up to 120 characters.");
    }
    with guard {
        trip = find_trip(user, trip_id);
        payer = member_by_id(trip, payer_id);
        shares = shares_for(trip, amount, sharers, exact);
        trip.entries += 1;
        expense = trip +>:Spent:+> Expense(
            what=label,
            cents=0,
            split="exact" if exact else "equal",
            made=time.time(),
            seq=trip.entries,
        );
        fill_expense(expense, label, payer, shares);
        return expense;
    }
}

impl change_expense(
    user: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharers: list[str],
    exact: list[str],
) {
    label = what.strip();
    if label == "" or len(label) > 120 {
        raise RemoteRejected(detail="Say what the expense was for, in up to 120 characters.");
    }
    with guard {
        expense = find_expense(user, expense_id);
        trip = trip_of_expense(expense);
        check_current(trip, expense);
        payer = member_by_id(trip, payer_id);
        shares = shares_for(trip, amount, sharers, exact);
        expense.split = "exact" if exact else "equal";
        fill_expense(expense, label, payer, shares);
    }
}

impl drop_expense(user: str, expense_id: str) {
    with guard {
        expense = find_expense(user, expense_id);
        trip = trip_of_expense(expense);
        check_current(trip, expense);
        trip del ->:Spent:-> expense;
    }
}

impl check_current(trip: Trip, expense: Expense) {
    current = {p.account for p in [trip ->:Member:->]};
    for p in [expense ->:PaidBy:->] + [expense ->:ShareOf:->] {
        if p.account not in current {
            raise RemoteRejected(
                detail=f"{p.email} has left the trip, so this expense can no longer change."
            );
        }
    }
}

impl expense_view(expense: Expense) -> ExpenseView {
    payer = [expense ->:PaidBy:->][0];
    return ExpenseView(
        id=jid(expense),
        what=expense.what,
        cents=expense.cents,
        payer=jid(payer),
        payer_email=payer.email,
        split=expense.split,
        made=expense.made,
        shares=[
            ShareView(person=jid([e -->][0]), email=[e -->][0].email, cents=e.cents)
            for e in [edge expense ->:ShareOf:->]
        ],
    );
}

impl expenses_of(trip: Trip) -> list[ExpenseView] {
    newest = sorted([trip ->:Spent:->], key=lambda (x: Expense) -> int { -x.seq });
    return [expense_view(x) for x in newest];
}

impl new_trip(user: str, name: str, currency: str) -> Trip {
    title = name.strip();
    money = currency.strip().upper();
    if title == "" or len(title) > 80 {
        raise RemoteRejected(detail="Give the trip a name of up to 80 characters.");
    }
    if len(money) != 3 or not money.isalpha() {
        raise RemoteRejected(detail="A currency is a three-letter code, such as EUR or USD.");
    }
    with guard {
        taken = {t.code for t in [root.shared --> [?:Trip]]};
        code = "".join([random.choice(code_letters) for i in range(8)]);
        while code in taken {
            code = "".join([random.choice(code_letters) for i in range(8)]);
        }
        me = person_for(user);
        trip = root.shared ++> Trip(
            name=title, currency=money, code=code, made=time.time(), joins=1
        );
        trip +>:Member(seq=0):+> me;
        return trip;
    }
}

impl join_by_code(user: str, code: str) -> Trip {
    wanted = code.strip().upper().replace(" ", "").replace("-", "");
    with guard {
        found = [root.shared --> [?:Trip, code == wanted]];
        if not found or wanted == "" {
            raise RemoteRejected(detail="No trip has that invite code.");
        }
        trip = found[0];
        me = person_for(user);
        if not [trip ->:Member:-> [?:Person, account == user]] {
            trip +>:Member(seq=trip.joins):+> me;
            trip.joins += 1;
        }
        return trip;
    }
}

impl leave(user: str, trip_id: str) {
    with guard {
        trip = find_trip(user, trip_id);
        me = person_for(user);
        if balance_of(trip, me) != 0 {
            raise RemoteRejected(
                detail="You can leave a trip only when your balance in it is zero."
            );
        }
        trip del ->:Member:-> me;
    }
}

impl trips_of(user: str) -> list[TripSummary] {
    me = person_for(user);
    trips = sorted([me <-:Member:<-], key=lambda (t: Trip) -> float { -t.made });
    return [
        TripSummary(
            id=jid(t),
            name=t.name,
            currency=t.currency,
            members=len([t ->:Member:->]),
            balance=balance_of(t, me),
        )
        for t in trips
    ];
}

impl view_trip(user: str, trip_id: str) -> TripView {
    trip = find_trip(user, trip_id);
    me = person_for(user);
    sums = sums_of(trip);
    return TripView(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        me=jid(me),
        members=[
            MemberView(
                id=jid(p),
                email=p.email,
                paid=sums.get(p.account, (0, 0))[0],
                share=sums.get(p.account, (0, 0))[1],
                balance=sums.get(p.account, (0, 0))[0] - sums.get(p.account, (0, 0))[1],
                me=p.account == user,
            )
            for p in members_of(trip)
        ],
        expenses=expenses_of(trip),
        payments=payments_of(trip),
        settle=settle_up(trip),
    );
}

impl remind_owing(day: str) -> int {
    made = 0;
    for trip in [root.shared --> [?:Trip]] {
        sums = sums_of(trip);
        tid = jid(trip);
        for p in members_of(trip) {
            (paid, owes) = sums.get(p.account, (0, 0));
            owing = owes - paid;
            if owing <= remind_over {
                continue;
            }
            text = f"You owe {fmt_cents(owing)} in {trip.name}";
            earlier = [p ->:Reminds:-> [?:Reminder, trip == tid]];
            if earlier {
                earlier[0].text = text;
                earlier[0].day = day;
            } else {
                p +>:Reminds:+> Reminder(text=text, trip=tid, day=day);
            }
            made += 1;
        }
    }
    return made;
}

impl daily_reminders(day: str) -> int {
    with guard {
        clocks = [root.shared --> [?:Clock]];
        clock = clocks[0] if clocks else root.shared ++> Clock();
        if clock.last_day == day {
            return 0;
        }
        clock.last_day = day;
        return remind_owing(day);
    }
}

impl reminders_of(user: str) -> list[ReminderView] {
    me = person_for(user);
    return [ReminderView(id=jid(r), text=r.text, trip=r.trip) for r in [me ->:Reminds:->]];
}

impl dismiss(user: str, reminder_id: str) {
    with guard {
        me = person_for(user);
        for r in [me ->:Reminds:->] {
            if jid(r) == reminder_id {
                me del ->:Reminds:-> r;
                return;
            }
        }
        raise RemoteRejected(detail="There is no such reminder.");
    }
}

impl home_of(user: str) -> Home {
    with guard {
        me = person_for(user);
        return Home(email=me.email, trips=trips_of(user), reminders=reminders_of(user));
    }
}
