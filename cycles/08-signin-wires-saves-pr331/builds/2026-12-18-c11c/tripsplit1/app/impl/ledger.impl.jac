impl email_of(uid: str) -> str {
    return uid.replace(" at ", "@");
}

impl person_for(uid: str) -> Person {
    found = [root.shared --> [?:Person, user == uid]];
    if found {
        return found[0];
    }
    email = email_of(uid);
    p = Person(user=uid, email=email, name=email.split("@")[0]);
    root.shared ++> p;
    return p;
}

impl trips_of(p: Person) -> list[Trip] {
    return sorted([p ->:Member:-> [?:Trip]], key=lambda (t: Trip) -> float { -t.created });
}

impl fresh_code -> str {
    while True {
        pick = "".join([random.choice(CODE_LETTERS) for _ in range(6)]);
        if not [root.shared --> [?:Trip, code == pick]] {
            return pick;
        }
    }
}

impl new_trip(p: Person, name: str, currency: str) -> Trip {
    title = " ".join(name.split());
    if title == "" {
        raise RemoteRejected(detail="Give the trip a name.");
    }
    if len(title) > 80 {
        raise RemoteRejected(detail="A trip's name is at most 80 characters.");
    }
    cur = currency.strip().upper();
    if not re.fullmatch("[A-Z]{3}", cur) {
        raise RemoteRejected(detail="A currency is a three-letter code, such as EUR.");
    }
    t = Trip(name=title, currency=cur, code=fresh_code(), created=time.time());
    root.shared ++> t;
    add_member(p, t);
    return t;
}

impl add_member(p: Person, t: Trip) {
    if t in [p ->:Member:->] {
        return;
    }
    t.joined += 1;
    p +>:Member(seq=t.joined):+> t;
}

impl join_by_code(p: Person, code: str) -> Trip {
    wanted = "".join(code.split()).upper();
    found = [root.shared --> [?:Trip, code == wanted]];
    if not found {
        raise RemoteRejected(detail="No trip has that invite code.");
    }
    add_member(p, found[0]);
    return found[0];
}

impl trip_for(p: Person, id: str) -> Trip {
    t = jobj(id);
    if not isinstance(t, Trip) or t not in [p ->:Member:->] {
        raise RemoteRejected(detail="That trip doesn't exist, or you aren't a member of it.");
    }
    return t;
}

impl members_of(t: Trip) -> list[Person] {
    ranked = sorted([edge t <-:Member:<-], key=lambda (e: Member) -> int { e.seq });
    return [[e <--][0] for e in ranked];
}

impl read_amount(text: str) -> int {
    try {
        cents = parse_amount(text);
    } except ValueError as e {
        raise RemoteRejected(detail=str(e));
    }
    if cents > MAX_CENTS {
        raise RemoteRejected(detail="That amount is too large.");
    }
    return cents;
}

impl current_member(t: Trip, uid: str) -> Person {
    for q in members_of(t) {
        if q.user == uid {
            return q;
        }
    }
    raise RemoteRejected(detail="Only members of the trip can pay or share an expense.");
}

impl shares_for(
    t: Trip, amount: int, among: list[str], exact: dict[str, str]
) -> list[tuple[Person, int]] {
    if exact {
        out: list[tuple[Person, int]] = [];
        for q in members_of(t) {
            if q.user in exact and exact[q.user].strip() != "" {
                cents = read_amount(exact[q.user]);
                if cents > 0 {
                    out.append((q, cents));
                }
            }
        }
        for uid in exact {
            current_member(t, uid);
        }
        total = sum([c for (_, c) in out]);
        if total != amount {
            raise RemoteRejected(
                detail=f"The shares add up to {money_text(total)}, not {money_text(amount)}."
            );
        }
        return out;
    }
    for uid in among {
        current_member(t, uid);
    }
    sharers = [q for q in members_of(t) if q.user in among];
    if not sharers {
        raise RemoteRejected(detail="Pick at least one member to share it.");
    }
    return [(q, c) for (q, c) in zip(sharers, split_equal(amount, len(sharers)))];
}

impl write_expense(
    x: Expense, t: Trip, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
) {
    title = " ".join(what.split());
    if title == "" {
        raise RemoteRejected(detail="Say what the expense was for.");
    }
    if len(title) > 120 {
        raise RemoteRejected(detail="Keep what it was for to 120 characters.");
    }
    cents = read_amount(amount);
    if cents <= 0 {
        raise RemoteRejected(detail="An expense is more than 0.00.");
    }
    who = current_member(t, payer);
    shares = shares_for(t, cents, among, exact);
    for old in [x ->:PaidBy:->] {
        x del ->:PaidBy:-> old;
    }
    for old in [x ->:Owes:->] {
        x del ->:Owes:-> old;
    }
    x.what = title;
    x.amount = cents;
    x.exact = len(exact) > 0;
    x +>:PaidBy:+> who;
    for (q, c) in shares {
        x +>:Owes(cents=c):+> q;
    }
}

impl add_expense(
    t: Trip, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
) -> Expense {
    x = Expense(what="", amount=0, created=time.time(), seq=t.entries + 1);
    write_expense(x, t, what, amount, payer, among, exact);
    t.entries += 1;
    t +>:Holds:+> x;
    return x;
}

impl edit_expense(
    t: Trip, id: str, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
) -> Expense {
    x = expense_for(t, id);
    write_expense(x, t, what, amount, payer, among, exact);
    return x;
}

impl delete_expense(t: Trip, id: str) {
    remove(expense_for(t, id));
}

impl expense_for(t: Trip, id: str) -> Expense {
    x = jobj(id);
    if not isinstance(x, Expense) or x not in [t ->:Holds:->] {
        raise RemoteRejected(detail="That expense isn't in this trip.");
    }
    return x;
}

impl expenses_of(t: Trip) -> list[Expense] {
    return sorted([t ->:Holds:-> [?:Expense]], key=lambda (x: Expense) -> int { -x.seq });
}

impl payer_of(x: Expense) -> Person {
    return [x ->:PaidBy:-> [?:Person]][0];
}

impl shares_of(x: Expense) -> list[tuple[Person, int]] {
    return [([e -->][0], e.cents) for e in [edge x ->:Owes:->]];
}

impl tallies_of(t: Trip) -> dict[str, Tally] {
    out: dict[str, Tally] = {q.user: Tally() for q in members_of(t)};
    for x in expenses_of(t) {
        payer = payer_of(x).user;
        out.setdefault(payer, Tally()).paid += x.amount;
        for (q, c) in shares_of(x) {
            out.setdefault(q.user, Tally()).owes += c;
        }
    }
    for y in payments_of(t) {
        out.setdefault(sender_of(y).user, Tally()).paid += y.amount;
        out.setdefault(receiver_of(y).user, Tally()).owes += y.amount;
    }
    return out;
}

impl balances_of(t: Trip) -> dict[str, int] {
    return {uid: k.paid - k.owes for (uid, k) in tallies_of(t).items()};
}

impl leave(p: Person, t: Trip) {
    if balances_of(t).get(p.user, 0) != 0 {
        raise RemoteRejected(detail="You can leave a trip only when your balance in it is zero.");
    }
    p del ->:Member:-> t;
    if not [t <-:Member:<-] {
        remove(t);
    }
}

impl add_payment(t: Trip, sender: str, receiver: str, amount: str) -> Payment {
    cents = read_amount(amount);
    if cents <= 0 {
        raise RemoteRejected(detail="A payment is more than 0.00.");
    }
    if sender == receiver {
        raise RemoteRejected(detail="A payment goes from one member to another.");
    }
    (a, b) = (current_member(t, sender), current_member(t, receiver));
    t.entries += 1;
    y = Payment(amount=cents, created=time.time(), seq=t.entries);
    t +>:Logs:+> y;
    y +>:Sends:+> a;
    y +>:Gets:+> b;
    return y;
}

impl delete_payment(t: Trip, id: str) {
    remove(payment_for(t, id));
}

impl payment_for(t: Trip, id: str) -> Payment {
    y = jobj(id);
    if not isinstance(y, Payment) or y not in [t ->:Logs:->] {
        raise RemoteRejected(detail="That payment isn't in this trip.");
    }
    return y;
}

impl payments_of(t: Trip) -> list[Payment] {
    return sorted([t ->:Logs:-> [?:Payment]], key=lambda (y: Payment) -> int { -y.seq });
}

impl sender_of(x: Payment) -> Person {
    return [x ->:Sends:-> [?:Person]][0];
}

impl receiver_of(x: Payment) -> Person {
    return [x ->:Gets:-> [?:Person]][0];
}

impl settle_plan(t: Trip) -> list[tuple[str, str, int]] {
    return settle_up(balances_of(t));
}

impl remind_debtors(today: str) -> int {
    sent = 0;
    for t in [root.shared --> [?:Trip]] {
        balances = balances_of(t);
        tid = jid(t);
        for q in members_of(t) {
            owed = -balances.get(q.user, 0);
            if owed <= REMIND_OVER or [q ->:Reminds:-> [?:Reminder, trip == tid, day == today]] {
                continue;
            }
            for old in [q ->:Reminds:-> [?:Reminder, trip == tid, dismissed == False]] {
                old.dismissed = True;
            }
            q +>:Reminds:+> Reminder(
                text=f"You owe {money_text(owed)} in {t.name}",
                trip=tid,
                day=today,
                created=time.time(),
            );
            sent += 1;
        }
    }
    return sent;
}

impl reminders_of(p: Person) -> list[Reminder] {
    return sorted(
        [p ->:Reminds:-> [?:Reminder, dismissed == False]],
        key=lambda (r: Reminder) -> float { -r.created },
    );
}

impl dismiss(p: Person, id: str) {
    r = jobj(id);
    if not isinstance(r, Reminder) or r not in [p ->:Reminds:->] {
        raise RemoteRejected(detail="That reminder isn't yours.");
    }
    r.dismissed = True;
}
