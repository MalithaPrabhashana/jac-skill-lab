impl person_of(who: str) -> Person {
    found = [root.shared --> [?:Person, user == who]];
    if found {
        return found[0];
    }
    with book {
        found = [root.shared --> [?:Person, user == who]];
        if found {
            return found[0];
        }
        return root.shared ++> Person(user=who);
    }
}

impl trips_of(who: str) -> list[Trip] {
    return [person_of(who) ->:Member:->];
}

impl is_member(who: str, trip: Trip) -> bool {
    return any([jid(t) == jid(trip) for t in trips_of(who)]);
}

impl members_of(trip: Trip) -> list[Person] {
    return [trip <-:Member:<-];
}

impl member_users(trip: Trip) -> list[str] {
    return [p.user for p in members_of(trip)];
}

impl display_name(p: Person) -> str {
    return p.email if p.email != "" else p.user;
}

impl name_of(trip: Trip, who: str) -> str {
    found = [p for p in members_of(trip) if p.user == who];
    if found {
        return display_name(found[0]);
    }
    return who;
}

impl trip_for(who: str, trip_id: str) -> Trip {
    found = jobj(trip_id);
    if isinstance(found, Trip) and is_member(who, found) {
        return found;
    }
    raise RemoteRejected(detail="No such trip, or you are not a member of it");
}

impl fresh_code -> str {
    alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    return "".join([secrets.choice(alphabet) for _ in range(8)]);
}

impl new_trip(who: str, name: str, currency: str) -> Trip {
    me = person_of(who);
    with book {
        invite = fresh_code();
        while len([root.shared --> [?:Trip, code == invite]]) > 0 {
            invite = fresh_code();
        }
        trip = root.shared ++> Trip(name=name, currency=currency, code=invite);
        me +>:Member:+> trip;
        return trip;
    }
}

impl join_by_code(who: str, invite: str) -> Trip {
    wanted = "".join(invite.upper().split()).replace("-", "");
    found = [root.shared --> [?:Trip, code == wanted]];
    if not found {
        raise RemoteRejected(detail="No trip has that invite code");
    }
    trip = found[0];
    me = person_of(who);
    with book {
        if not is_member(who, trip) {
            me +>:Member:+> trip;
        }
    }
    return trip;
}

impl drop_membership(who: str, trip: Trip) {
    if balance_of(trip, who) != 0 {
        raise RemoteRejected(detail="you can leave a trip only when your balance in it is zero");
    }
    me = person_of(who);
    me del ->:Member:-> trip;
}

impl claim_email(who: str, address: str) -> str {
    me = person_of(who);
    with book {
        if me.email != "" {
            return me.email;
        }
        taken = [root.shared --> [?:Person, email == address]];
        if taken and jid(taken[0]) != jid(me) {
            raise RemoteRejected(detail="that email belongs to another person");
        }
        me.email = address;
        return address;
    }
}

impl expenses_of(trip: Trip) -> list[Expense] {
    return [trip ->:Holds:->];
}

impl expense_of(trip: Trip, expense_id: str) -> Expense {
    found = jobj(expense_id);
    if isinstance(found, Expense) and any([jid(e) == jid(found) for e in expenses_of(trip)]) {
        return found;
    }
    raise RemoteRejected(detail="No such expense in this trip");
}

impl add_expense(trip: Trip, what: str, cents: int, payer: str, shares: dict[str, int]) -> Expense {
    return trip +>:Holds:+> Expense(
        what=what, cents=cents, payer=payer, shares=shares, when=int(time.time() * 1000)
    );
}

impl add_payment(trip: Trip, payer: str, payee: str, cents: int) -> Expense {
    members = member_users(trip);
    if payer == payee or payer not in members or payee not in members {
        raise RemoteRejected(detail="a payment goes from one member of the trip to another");
    }
    if cents <= 0 {
        raise RemoteRejected(detail="a payment is more than zero");
    }
    return trip +>:Holds:+> Expense(
        what="Payment",
        cents=cents,
        payer=payer,
        shares={payee: cents},
        when=int(time.time() * 1000),
        kind="payment",
    );
}

impl remove_expense(trip: Trip, expense_id: str) {
    remove(expense_of(trip, expense_id));
}

impl balances_of(trip: Trip) -> dict[str, int] {
    bal: dict[str, int] = {};
    for p in members_of(trip) {
        bal[p.user] = 0;
    }
    for e in expenses_of(trip) {
        bal[e.payer] = bal.get(e.payer, 0) + e.cents;
        for (who, cents) in e.shares.items() {
            bal[who] = bal.get(who, 0) - cents;
        }
    }
    return bal;
}

impl balance_of(trip: Trip, who: str) -> int {
    return balances_of(trip).get(who, 0);
}

impl breakdown_of(trip: Trip) -> dict[str, list[int]] {
    out: dict[str, list[int]] = {};
    for p in members_of(trip) {
        out[p.user] = [0, 0, 0];
    }
    for e in expenses_of(trip) {
        if e.payer not in out {
            out[e.payer] = [0, 0, 0];
        }
        if e.kind == "payment" {
            out[e.payer][2] += e.cents;
            for (who, cents) in e.shares.items() {
                if who not in out {
                    out[who] = [0, 0, 0];
                }
                out[who][2] -= cents;
            }
        } else {
            out[e.payer][0] += e.cents;
            for (who, cents) in e.shares.items() {
                if who not in out {
                    out[who] = [0, 0, 0];
                }
                out[who][1] += cents;
            }
        }
    }
    return out;
}

impl daily_reminders {
    remind_everyone(time.strftime("%Y-%m-%d", time.localtime()));
}

impl notes_of(who: str) -> list[tuple[str, str]] {
    found: list[tuple[str, str]] = [];
    for t in trips_of(who) {
        for n in t.notes {
            if n.startswith(who + "|") {
                found.append((jid(t), n.split("|", 1)[1]));
            }
        }
    }
    return found;
}

impl dismiss(who: str, trip: Trip) {
    mine = [n for n in trip.notes if n.startswith(who + "|")];
    if len(mine) == 0 {
        raise RemoteRejected(detail="No such reminder");
    }
    trip.notes = [n for n in trip.notes if not n.startswith(who + "|")];
}

impl remind_everyone(today: str) -> int {
    made = 0;
    for t in [root.shared --> [?:Trip]] {
        if t.reminded_on == today {
            continue;
        }
        bal = balances_of(t);
        notes: list[str] = [];
        for p in members_of(t) {
            owed = -bal.get(p.user, 0);
            if owed > threshold_cents {
                notes.append(p.user + "|You owe " + format_cents(owed) + " in " + t.name);
                made += 1;
            }
        }
        t.notes = notes;
        t.reminded_on = today;
    }
    return made;
}
