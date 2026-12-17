impl account_for(email: str) -> str {
    out = "u.";
    for ch in email.strip().lower() {
        if ch.isascii() and (ch.isalnum() or ch == "." or ch == "_") {
            out += ch;
        } else {
            out += "-" + format(ord(ch), "x") + "-";
        }
    }
    return out;
}

impl email_of(account: str) -> str {
    if not account.startswith("u.") {
        return account;
    }
    out = "";
    rest = account[2:];
    i = 0;
    while i < len(rest) {
        if rest[i] == "-" {
            end = rest.index("-", i + 1);
            out += chr(int(rest[i + 1:end], 16));
            i = end + 1;
        } else {
            out += rest[i];
            i += 1;
        }
    }
    return out;
}

impl Tally.balance -> int {
    return self.paid + self.sent - self.share - self.received;
}

impl person_of(account: str) -> Person {
    if account == "" {
        raise RemoteRejected(detail="Sign in first.");
    }
    wanted = account;
    found = [root.shared --> [?:Person, account == wanted]];
    if found {
        return found[0];
    }
    p = Person(account=account, email=email_of(account));
    root.shared ++> p;
    return p;
}

impl members_of(trip: Trip) -> list[Person] {
    links = [edge trip ->:Member:->];
    links.sort(key=lambda (m: Member) -> int { m.joined });
    return [[m -->][0] for m in links];
}

impl is_member(trip: Trip, person: Person) -> bool {
    return len([trip ->:Member:-> person]) > 0;
}

impl trip_of(account: str, trip_id: str) -> Trip {
    me = person_of(account);
    t = jobj(trip_id);
    if not isinstance(t, Trip) or not is_member(t, me) {
        raise RemoteRejected(detail="No such trip, or you are not a member of it.");
    }
    return t;
}

impl new_code -> str {
    taken = {t.code for t in [root.shared --> [?:Trip]]};
    while True {
        code = "".join([random.choice(CODE_LETTERS) for _ in range(6)]);
        if code not in taken {
            return code;
        }
    }
}

impl new_trip(account: str, name: str, currency: str) -> Trip {
    title = " ".join(name.split());
    if title == "" {
        raise RemoteRejected(detail="Give the trip a name.");
    }
    if len(title) > 80 {
        raise RemoteRejected(detail="A trip's name is at most 80 characters.");
    }
    cur = currency.strip().upper();
    if cur not in CURRENCIES {
        raise RemoteRejected(detail="Pick a currency from the list.");
    }
    me = person_of(account);
    with guard {
        t = Trip(name=title, currency=cur, code=new_code(), made=time.time());
        root.shared ++> t;
        t.seq += 1;
        t +>:Member(joined=t.seq):+> me;
    }
    return t;
}

impl join_by_code(account: str, code: str) -> Trip {
    wanted = "".join(code.split()).upper().replace("-", "");
    me = person_of(account);
    found = [root.shared --> [?:Trip, code == wanted]];
    if wanted == "" or not found {
        raise RemoteRejected(detail="No trip has that invite code.");
    }
    t = found[0];
    with guard {
        if not is_member(t, me) {
            t.seq += 1;
            t +>:Member(joined=t.seq):+> me;
        }
    }
    return t;
}

impl leave(account: str, trip_id: str) {
    t = trip_of(account, trip_id);
    me = person_of(account);
    with guard {
        mine = tallies(t).get(jid(me), Tally());
        if mine.balance() != 0 {
            raise RemoteRejected(
                detail="You can leave a trip only when your balance in it is zero."
            );
        }
        t del ->:Member:-> me;
    }
}

impl tallies(trip: Trip) -> dict[str, Tally] {
    out: dict[str, Tally] = {};
    for p in members_of(trip) {
        out[jid(p)] = Tally();
    }
    for item in [trip ->:Logged:->] {
        cents = 0;
        payment = isinstance(item, Payment);
        if isinstance(item, Expense) {
            cents = item.cents;
        } elif isinstance(item, Payment) {
            cents = item.cents;
        }
        for payer in [item ->:PaidBy:->] {
            t = out.setdefault(jid(payer), Tally());
            if payment {
                t.sent += cents;
            } else {
                t.paid += cents;
            }
        }
        for owed in [edge item ->:Owes:->] {
            who = [owed -->][0];
            t = out.setdefault(jid(who), Tally());
            if payment {
                t.received += owed.cents;
            } else {
                t.share += owed.cents;
            }
        }
    }
    return out;
}

impl names_in(people: list[Person]) -> dict[str, str] {
    short: dict[str, str] = {};
    counts: dict[str, int] = {};
    for p in people {
        local = p.email.split("@")[0];
        counts[local] = counts.get(local, 0) + 1;
    }
    for p in people {
        local = p.email.split("@")[0];
        short[jid(p)] = local if counts[local] == 1 else p.email;
    }
    return short;
}

impl cents_of(text: str, label: str) -> int {
    try {
        return parse_cents(text);
    } except ValueError as err {
        raise RemoteRejected(detail=f"{label}: {err}");
    }
}

impl member_by_id(trip: Trip, person_id: str) -> Person {
    for p in members_of(trip) {
        if jid(p) == person_id {
            return p;
        }
    }
    raise RemoteRejected(detail="That person is not a member of this trip.");
}

impl entry_of(trip: Trip, entry_id: str) -> Expense | Payment {
    for item in [trip ->:Logged:->] {
        if jid(item) == entry_id {
            if isinstance(item, Expense) {
                return item;
            }
            if isinstance(item, Payment) {
                return item;
            }
        }
    }
    raise RemoteRejected(detail="That entry is not in this trip.");
}

impl save_expense(
    account: str,
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> Expense {
    t = trip_of(account, trip_id);
    label = " ".join(what.split());
    if label == "" {
        raise RemoteRejected(detail="Say what the expense was for.");
    }
    if len(label) > 120 {
        raise RemoteRejected(detail="Keep the description to 120 characters.");
    }
    cents = cents_of(amount, "Amount");
    if cents <= 0 {
        raise RemoteRejected(detail="The amount must be more than 0.00.");
    }
    payer = member_by_id(t, payer_id);
    wanted = set(sharer_ids);
    if not wanted {
        raise RemoteRejected(detail="Pick at least one member to share it.");
    }
    sharers = [p for p in members_of(t) if jid(p) in wanted];
    if len(sharers) != len(wanted) {
        raise RemoteRejected(detail="Everyone sharing it must be a member of this trip.");
    }
    shares: list[int] = [];
    if exact {
        if set(exact.keys()) != wanted {
            raise RemoteRejected(detail="Give an exact amount for each member sharing it.");
        }
        for p in sharers {
            part = cents_of(exact[jid(p)], "Share of " + p.email);
            shares.append(part);
        }
        if sum(shares) != cents {
            raise RemoteRejected(
                detail=f"The exact shares add up to {show_cents(sum(shares))}, not "
                    f"{show_cents(cents)}.",
            );
        }
    } else {
        shares = equal_split(cents, len(sharers));
    }
    with guard {
        e: Expense | None = None;
        if expense_id == "" {
            t.seq += 1;
            e = Expense(what=label, cents=cents, exact=bool(exact), made=time.time(), num=t.seq);
            t +>:Logged:+> e;
        } else {
            found = entry_of(t, expense_id);
            if not isinstance(found, Expense) {
                raise RemoteRejected(detail="That entry is a payment, not an expense.");
            }
            e = found;
            e.what = label;
            e.cents = cents;
            e.exact = bool(exact);
            for old in [edge e ->:PaidBy:->] {
                del old;
            }
            for gone in [edge e ->:Owes:->] {
                del gone;
            }
        }
        e +>:PaidBy:+> payer;
        for (p, part) in zip(sharers, shares) {
            if part > 0 {
                e +>:Owes(cents=part):+> p;
            }
        }
        return e;
    }
}

impl drop_entry(account: str, trip_id: str, entry_id: str) {
    t = trip_of(account, trip_id);
    with guard {
        remove(entry_of(t, entry_id));
    }
}

impl record_payment(account: str, trip_id: str, from_id: str, to_id: str, amount: str) -> Payment {
    t = trip_of(account, trip_id);
    payer = member_by_id(t, from_id);
    payee = member_by_id(t, to_id);
    if payer == payee {
        raise RemoteRejected(detail="A payment goes from one member to another.");
    }
    cents = cents_of(amount, "Amount");
    if cents <= 0 {
        raise RemoteRejected(detail="The amount must be more than 0.00.");
    }
    with guard {
        t.seq += 1;
        p = Payment(cents=cents, made=time.time(), num=t.seq);
        t +>:Logged:+> p;
        p +>:PaidBy:+> payer;
        p +>:Owes(cents=cents):+> payee;
        return p;
    }
}

impl settle_up(trip: Trip, names: dict[str, str]) -> list[TransferView] {
    sums = tallies(trip);
    moves = settle({k: s.balance() for (k, s) in sums.items()});
    return [
        TransferView(
            from_id=m.payer,
            from_name=names.get(m.payer, "?"),
            to_id=m.payee,
            to_name=names.get(m.payee, "?"),
            amount=show_cents(m.cents),
        )
        for m in moves
    ];
}

impl entries_of(trip: Trip, names: dict[str, str]) -> list[EntryView] {
    rows: list[tuple[int, EntryView]] = [];
    for item in [trip ->:Logged:->] {
        payers = [item ->:PaidBy:->];
        payer = payers[0] if payers else None;
        payer_id = jid(payer) if payer is not None else "";
        payer_name = names.get(payer_id, payer.email if payer is not None else "?");
        shares: list[ShareView] = [];
        for owed in [edge item ->:Owes:->] {
            who = [owed -->][0];
            shares.append(
                ShareView(
                    person_id=jid(who),
                    name=names.get(jid(who), who.email),
                    amount=show_cents(owed.cents),
                ),
            );
        }
        if isinstance(item, Expense) {
            rows.append((
                item.num,
                EntryView(
                    id=jid(item),
                    kind="expense",
                    what=item.what,
                    amount=show_cents(item.cents),
                    day=time.strftime("%Y-%m-%d", time.localtime(item.made)),
                    payer_id=payer_id,
                    payer_name=payer_name,
                    exact=item.exact,
                    shares=shares,
                ),
            ));
        } elif isinstance(item, Payment) {
            rows.append((
                item.num,
                EntryView(
                    id=jid(item),
                    kind="payment",
                    what="Payment",
                    amount=show_cents(item.cents),
                    day=time.strftime("%Y-%m-%d", time.localtime(item.made)),
                    payer_id=payer_id,
                    payer_name=payer_name,
                    exact=True,
                    shares=shares,
                ),
            ));
        }
    }
    rows.sort(key=lambda (r: tuple[int, EntryView]) -> int { -r[0] });
    return [r[1] for r in rows];
}

impl send_reminders(day: str) -> int {
    sent = 0;
    with guard {
        for t in [root.shared --> [?:Trip]] {
            sums = tallies(t);
            for p in members_of(t) {
                owed = -sums[jid(p)].balance();
                if owed <= OWING_LIMIT {
                    continue;
                }
                mine = [p ->:Told:-> [?:Reminder, trip_id == jid(t)]];
                if any([r.day == day for r in mine]) {
                    continue;
                }
                for old in mine {
                    remove(old);
                }
                p +>:Told:+> Reminder(
                    trip_id=jid(t), text=f"You owe {show_cents(owed)} in {t.name}", day=day
                );
                sent += 1;
            }
        }
    }
    return sent;
}

impl dismiss(account: str, reminder_id: str) {
    me = person_of(account);
    for r in [me ->:Told:-> [?:Reminder]] {
        if jid(r) == reminder_id {
            r.dismissed = True;
            return;
        }
    }
    raise RemoteRejected(detail="No such reminder.");
}

impl daily_reminders {
    send_reminders(time.strftime("%Y-%m-%d"));
}

impl home_of(account: str) -> HomeView {
    me = person_of(account);
    cards: list[TripCard] = [];
    trips = [me <-:Member:<-];
    trips.sort(key=lambda (t: Trip) -> float { -t.made });
    for t in trips {
        mine = tallies(t).get(jid(me), Tally()).balance();
        cards.append(
            TripCard(
                id=jid(t),
                name=t.name,
                currency=t.currency,
                members=len([t ->:Member:->]),
                balance=show_cents(mine),
                balance_cents=mine,
            ),
        );
    }
    joined = {c.id for c in cards};
    notes = [
        ReminderView(id=jid(r), text=r.text, trip_id=r.trip_id)
        for r in [me ->:Told:-> [?:Reminder, dismissed == False]]
        if r.trip_id in joined
    ];
    return HomeView(email=me.email, trips=cards, reminders=notes);
}

impl view_of(account: str, trip_id: str) -> TripView {
    t = trip_of(account, trip_id);
    me = person_of(account);
    people = members_of(t);
    names = names_in(people);
    sums = tallies(t);
    rows: list[MemberView] = [];
    for p in people {
        s = sums[jid(p)];
        rows.append(
            MemberView(
                id=jid(p),
                name=names[jid(p)],
                email=p.email,
                is_me=p == me,
                paid=show_cents(s.paid + s.sent),
                share=show_cents(s.share + s.received),
                sent=show_cents(s.sent),
                received=show_cents(s.received),
                balance=show_cents(s.balance()),
                balance_cents=s.balance(),
            ),
        );
    }
    return TripView(
        id=jid(t),
        name=t.name,
        currency=t.currency,
        code=t.code,
        me_id=jid(me),
        members=rows,
        entries=entries_of(t, names),
        settle=settle_up(t, names),
    );
}

impl dismiss_reminder(reminder_id: str) -> bool {
    dismiss(caller(), reminder_id);
    return True;
}

impl whoami -> str {
    return email_of(caller());
}

impl currencies -> list[str] {
    return CURRENCIES;
}

impl home -> HomeView {
    return home_of(caller());
}

impl create_trip(name: str, currency: str) -> str {
    return jid(new_trip(caller(), name, currency));
}

impl join_trip(code: str) -> str {
    return jid(join_by_code(caller(), code));
}

impl leave_trip(trip_id: str) -> bool {
    leave(caller(), trip_id);
    return True;
}

impl open_trip(trip_id: str) -> TripView {
    return view_of(caller(), trip_id);
}

impl add_expense(
    trip_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> str {
    return jid(save_expense(caller(), trip_id, "", what, amount, payer_id, sharer_ids, exact));
}

impl edit_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> str {
    return jid(
        save_expense(caller(), trip_id, expense_id, what, amount, payer_id, sharer_ids, exact)
    );
}

impl pay(trip_id: str, from_id: str, to_id: str, amount: str) -> str {
    return jid(record_payment(caller(), trip_id, from_id, to_id, amount));
}

impl delete_entry(trip_id: str, entry_id: str) -> bool {
    drop_entry(caller(), trip_id, entry_id);
    return True;
}
