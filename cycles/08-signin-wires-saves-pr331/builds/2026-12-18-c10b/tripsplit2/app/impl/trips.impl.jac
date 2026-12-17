impl email_of(user: str) -> str {
    return user.replace("~", "@");
}

impl name_of(user: str) -> str {
    return email_of(user).split("@")[0];
}

impl find_person(reg: Registry, user: str) -> Person | None {
    who = user;
    found = [reg ->:Knows:-> [?:Person, user == who]];
    return found[0] if len(found) > 0 else None;
}

impl person(reg: Registry, user: str) -> Person {
    found = find_person(reg, user);
    if found is not None {
        return found;
    }
    p = Person(user=user);
    reg +>:Knows:+> p;
    return p;
}

impl new_code(reg: Registry) -> str {
    rng = random.SystemRandom();
    forever {
        made = "".join([rng.choice(code_letters) for _ in range(6)]);
        if len([reg ->:Lists:-> [?:Trip, code == made]]) == 0 {
            return made;
        }
    }
}

impl member_trip(reg: Registry, user: str, trip_id: str) -> Trip {
    found = jobj(trip_id);
    if not isinstance(found, Trip) or not is_member(found, user) {
        raise Problem("That trip does not exist, or you are not a member of it.");
    }
    return found;
}

impl members(trip: Trip) -> list[Person] {
    people = [trip <-:Member:<-];
    return sorted(people, key=lambda (p: Person) -> int { [edge p ->:Member:-> trip][0].seq });
}

impl is_member(trip: Trip, user: str) -> bool {
    who = user;
    return len([trip <-:Member:<- [?:Person, user == who]]) > 0;
}

impl tallies(trip: Trip) -> dict[str, Tally] {
    book: dict[str, Tally] = {p.user: Tally() for p in members(trip)};
    for exp in [trip ->:Holds:->] {
        payer = payer_of(exp).user;
        if payer not in book {
            book[payer] = Tally();
        }
        book[payer].paid += exp.cents;
        for sh in shares_of(exp) {
            who = [sh -->][0].user;
            if who not in book {
                book[who] = Tally();
            }
            book[who].owes += sh.cents;
        }
    }
    for pay in [trip ->:Records:->] {
        sender = sender_of(pay).user;
        receiver = receiver_of(pay).user;
        for who in [sender, receiver] {
            if who not in book {
                book[who] = Tally();
            }
        }
        book[sender].paid += pay.cents;
        book[receiver].owes += pay.cents;
    }
    return book;
}

impl trip_balances(trip: Trip) -> dict[str, int] {
    book = tallies(trip);
    return {p.user: book[p.user].paid - book[p.user].owes for p in members(trip)};
}

impl summary(trip: Trip, user: str) -> TripSummary {
    mine = trip_balances(trip).get(user, 0);
    return TripSummary(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        member_count=len(members(trip)),
        my_balance=fmt_cents(mine),
        my_balance_cents=mine,
    );
}

impl trips_of(reg: Registry, user: str) -> list[TripSummary] {
    p = find_person(reg, user);
    if p is None {
        return [];
    }
    trips = sorted([p ->:Member:->], key=lambda (t: Trip) -> float { -t.created });
    return [summary(t, user) for t in trips];
}

impl create_trip(reg: Registry, user: str, name: str, currency: str) -> TripSummary {
    title = " ".join(name.split());
    if title == "" {
        raise Problem("Give the trip a name.");
    }
    if len(title) > 60 {
        raise Problem("A trip's name is at most 60 characters.");
    }
    money = currency.strip().upper();
    if len(money) != 3 or not money.isalpha() {
        raise Problem("A currency is a three-letter code, such as EUR.");
    }
    reg.trips_made += 1;
    trip = Trip(
        name=title,
        currency=money,
        code=new_code(reg),
        created=time.time() + reg.trips_made * 0.000001,
    );
    reg +>:Lists:+> trip;
    p = person(reg, user);
    trip.joins += 1;
    p +>:Member(seq=trip.joins):+> trip;
    return summary(trip, user);
}

impl join_trip(reg: Registry, user: str, code: str) -> TripSummary {
    wanted = "".join(code.split()).upper();
    found = [reg ->:Lists:-> [?:Trip, code == wanted]];
    if wanted == "" or len(found) == 0 {
        raise Problem("No trip has that invite code.");
    }
    trip = found[0];
    if not is_member(trip, user) {
        p = person(reg, user);
        trip.joins += 1;
        p +>:Member(seq=trip.joins):+> trip;
    }
    return summary(trip, user);
}

impl leave_trip(reg: Registry, user: str, trip_id: str) {
    trip = member_trip(reg, user, trip_id);
    owed = trip_balances(trip).get(user, 0);
    if owed != 0 {
        raise Problem(
            f"You can leave only when your balance is zero; it is {fmt_cents(owed)} "
            f"{trip.currency}.",
        );
    }
    p = person(reg, user);
    p del ->:Member:-> trip;
}

impl trip_view(reg: Registry, user: str, trip_id: str) -> TripView {
    trip = member_trip(reg, user, trip_id);
    return TripView(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        me=user,
        members=[
            MemberView(user=p.user, email=email_of(p.user), name=name_of(p.user))
            for p in members(trip)
        ],
        expenses=[
            expense_view(e)
            for e in sorted([trip ->:Holds:->], key=lambda (e: Expense) -> int { -e.seq })
        ],
        payments=[
            payment_view(pay)
            for pay in sorted([trip ->:Records:->], key=lambda (pay: Payment) -> int { -pay.seq })
        ],
        balances=balance_views(trip),
        settle=settle_views(trip),
    );
}

impl payer_of(exp: Expense) -> Person {
    return [exp ->:PaidBy:->][0];
}

impl shares_of(exp: Expense) -> list[Share] {
    return sorted([edge exp ->:Share:->], key=lambda (s: Share) -> int { s.seq });
}

impl expense_view(exp: Expense) -> ExpenseView {
    payer = payer_of(exp).user;
    return ExpenseView(
        id=jid(exp),
        what=exp.what,
        amount=fmt_cents(exp.cents),
        cents=exp.cents,
        payer=payer,
        payer_name=name_of(payer),
        exact=exp.exact,
        created=exp.created,
        shares=[
            ShareView(
                user=[sh -->][0].user,
                name=name_of([sh -->][0].user),
                amount=fmt_cents(sh.cents),
                cents=sh.cents,
            )
            for sh in shares_of(exp)
        ],
    );
}

impl trip_of(exp: Expense) -> Trip {
    holders = [exp <-:Holds:<-];
    if len(holders) == 0 {
        raise Problem("That expense does not exist, or you are not a member of its trip.");
    }
    return holders[0];
}

impl found_expense(reg: Registry, user: str, expense_id: str) -> Expense {
    found = jobj(expense_id);
    if not isinstance(found, Expense) {
        raise Problem("That expense does not exist, or you are not a member of its trip.");
    }
    trip = trip_of(found);
    if not is_member(trip, user) {
        raise Problem("That expense does not exist, or you are not a member of its trip.");
    }
    return found;
}

impl sender_of(pay: Payment) -> Person {
    return [pay ->:Sender:->][0];
}

impl receiver_of(pay: Payment) -> Person {
    return [pay ->:Receiver:->][0];
}

impl payment_view(pay: Payment) -> PaymentView {
    sender = sender_of(pay).user;
    receiver = receiver_of(pay).user;
    return PaymentView(
        id=jid(pay),
        from_user=sender,
        from_name=name_of(sender),
        to_user=receiver,
        to_name=name_of(receiver),
        amount=fmt_cents(pay.cents),
        cents=pay.cents,
        created=pay.created,
    );
}

impl balance_views(trip: Trip) -> list[BalanceView] {
    book = tallies(trip);
    return [
        BalanceView(
            user=p.user,
            name=name_of(p.user),
            paid=fmt_cents(book[p.user].paid),
            owes=fmt_cents(book[p.user].owes),
            balance=fmt_cents(book[p.user].paid - book[p.user].owes),
            balance_cents=book[p.user].paid - book[p.user].owes,
        )
        for p in members(trip)
    ];
}

impl settle_views(trip: Trip) -> list[Transfer] {
    return [
        Transfer(
            from_user=m.payer,
            from_name=name_of(m.payer),
            to_user=m.payee,
            to_name=name_of(m.payee),
            amount=fmt_cents(m.cents),
            cents=m.cents,
        )
        for m in settle(trip_balances(trip))
    ];
}

impl record_payment(
    reg: Registry, user: str, trip_id: str, from_user: str, to_user: str, amount: str
) -> TripView {
    trip = member_trip(reg, user, trip_id);
    if not is_member(trip, from_user) or not is_member(trip, to_user) {
        raise Problem("A payment is between two members of the trip.");
    }
    if from_user == to_user {
        raise Problem("A payment is from one member to another.");
    }
    try {
        cents = parse_cents(amount);
    } except ValueError as e {
        raise Problem(str(e));
    }
    if cents <= 0 {
        raise Problem("A payment is more than 0.00.");
    }
    trip.made += 1;
    pay = Payment(cents=cents, seq=trip.made, created=time.time());
    trip +>:Records:+> pay;
    pay +>:Sender:+> person(reg, from_user);
    pay +>:Receiver:+> person(reg, to_user);
    return trip_view(reg, user, trip_id);
}

impl delete_payment(reg: Registry, user: str, payment_id: str) -> TripView {
    found = jobj(payment_id);
    if not isinstance(found, Payment) {
        raise Problem("That payment does not exist, or you are not a member of its trip.");
    }
    pay: Payment = found;
    holders = [pay <-:Records:<-];
    if len(holders) == 0 or not is_member(holders[0], user) {
        raise Problem("That payment does not exist, or you are not a member of its trip.");
    }
    trip = holders[0];
    for who in [sender_of(pay).user, receiver_of(pay).user] {
        if not is_member(trip, who) {
            raise Problem(
                f"{name_of(who)} has left the trip, so this payment can no longer be changed."
            );
        }
    }
    trip del ->:Records:-> pay;
    del pay;
    return trip_view(reg, user, jid(trip));
}

impl still_members(trip: Trip, exp: Expense) {
    involved = [payer_of(exp).user] + [[sh -->][0].user for sh in shares_of(exp)];
    for who in involved {
        if not is_member(trip, who) {
            raise Problem(
                f"{name_of(who)} has left the trip, so this expense can no longer be changed."
            );
        }
    }
}

impl fill_expense(trip: Trip, exp: Expense, draft: ExpenseDraft) {
    what = " ".join(draft.what.split());
    if what == "" {
        raise Problem("Say what the expense was for.");
    }
    if len(what) > 80 {
        raise Problem("Say what it was for in at most 80 characters.");
    }
    try {
        cents = parse_cents(draft.amount);
    } except ValueError as e {
        raise Problem(str(e));
    }
    if cents <= 0 {
        raise Problem("An expense is more than 0.00.");
    }
    people = members(trip);
    by_user = {p.user: p for p in people};
    if draft.payer not in by_user {
        raise Problem("Whoever paid must be a member of the trip.");
    }
    for who in draft.sharers {
        if who not in by_user {
            raise Problem("Everyone who shares an expense must be a member of the trip.");
        }
    }
    sharers = [p for p in people if p.user in draft.sharers];
    if len(sharers) == 0 {
        raise Problem("Choose at least one member to share the expense.");
    }
    amounts: list[int] = [];
    if draft.exact {
        for p in sharers {
            given = draft.amounts.get(p.user, "").strip();
            try {
                amounts.append(parse_cents(given) if given != "" else 0);
            } except ValueError as e {
                raise Problem(f"{name_of(p.user)}'s share: {e}");
            }
        }
        if sum(amounts) != cents {
            raise Problem(
                f"The shares add up to {fmt_cents(sum(amounts))}, not {fmt_cents(cents)}."
            );
        }
        if max(amounts) == 0 {
            raise Problem("Give at least one member a share.");
        }
    } else {
        amounts = split_equal(cents, len(sharers));
    }
    for old in [edge exp ->:Share:->] {
        del old;
    }
    for old_pay in [edge exp ->:PaidBy:->] {
        del old_pay;
    }
    exp.what = what;
    exp.cents = cents;
    exp.exact = draft.exact;
    exp +>:PaidBy:+> by_user[draft.payer];
    for (i, p) in enumerate(sharers) {
        if amounts[i] > 0 {
            exp +>:Share(cents=amounts[i], seq=i):+> p;
        }
    }
}

impl add_expense(reg: Registry, user: str, trip_id: str, draft: ExpenseDraft) -> TripView {
    trip = member_trip(reg, user, trip_id);
    exp = Expense(what="", cents=0);
    fill_expense(trip, exp, draft);
    trip.made += 1;
    exp.seq = trip.made;
    exp.created = time.time();
    trip +>:Holds:+> exp;
    return trip_view(reg, user, trip_id);
}

impl edit_expense(reg: Registry, user: str, expense_id: str, draft: ExpenseDraft) -> TripView {
    exp = found_expense(reg, user, expense_id);
    trip = trip_of(exp);
    still_members(trip, exp);
    fill_expense(trip, exp, draft);
    return trip_view(reg, user, jid(trip));
}

impl delete_expense(reg: Registry, user: str, expense_id: str) -> TripView {
    exp = found_expense(reg, user, expense_id);
    trip = trip_of(exp);
    still_members(trip, exp);
    trip del ->:Holds:-> exp;
    del exp;
    return trip_view(reg, user, jid(trip));
}

impl send_reminders(reg: Registry, day: str) -> int {
    sent = 0;
    for trip in [reg ->:Lists:->] {
        balances = trip_balances(trip);
        for p in members(trip) {
            owed = -balances.get(p.user, 0);
            membership = [edge p ->:Member:-> trip][0];
            if owed <= reminder_floor or membership.reminded_day == day {
                continue;
            }
            for old in [p ->:Reminds:->] {
                if trip in [old ->:About:->] {
                    p del ->:Reminds:-> old;
                    del old;
                }
            }
            note = Reminder(
                text=f"You owe {fmt_cents(owed)} in {trip.name}",
                cents=owed,
                day=day,
                created=time.time(),
            );
            p +>:Reminds:+> note;
            note +>:About:+> trip;
            membership.reminded_day = day;
            sent += 1;
        }
    }
    return sent;
}

impl reminders_of(reg: Registry, user: str) -> list[ReminderView] {
    p = find_person(reg, user);
    if p is None {
        return [];
    }
    views: list[ReminderView] = [];
    for note in sorted([p ->:Reminds:->], key=lambda (r: Reminder) -> float { -r.created }) {
        about = [note ->:About:->];
        views.append(
            ReminderView(
                id=jid(note),
                text=note.text,
                day=note.day,
                trip_id=jid(about[0]) if len(about) > 0 else "",
                currency=about[0].currency if len(about) > 0 else "",
            ),
        );
    }
    return views;
}

impl dismiss_reminder(reg: Registry, user: str, reminder_id: str) -> list[ReminderView] {
    p = find_person(reg, user);
    found = jobj(reminder_id);
    if p is None or not isinstance(found, Reminder) {
        raise Problem("That reminder is not yours.");
    }
    note: Reminder = found;
    if note not in [p ->:Reminds:->] {
        raise Problem("That reminder is not yours.");
    }
    p del ->:Reminds:-> note;
    del note;
    return reminders_of(reg, user);
}
