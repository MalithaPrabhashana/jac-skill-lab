impl my_person(called: str) -> Person {
    found = [root ->:Is:->];
    if found {
        return found[0];
    }
    made = Person(name=called);
    root +>:Is:+> made;
    return made;
}

impl me_now -> Person {
    return my_person(caller());
}

impl trip_for(me: Person, trip_id: str) -> Trip {
    found = [t for t in [me ->:Member:->] if jid(t) == trip_id];
    if not found {
        raise RemoteRejected(detail="That trip is not one of yours.");
    }
    return found[0];
}

impl trips_of(me: Person) -> list[Trip] {
    return [me ->:Member:->];
}

impl members_of(trip: Trip) -> list[Person] {
    return [trip <-:Member:<-];
}

impl is_member(trip: Trip, who: Person) -> bool {
    for p in members_of(trip) {
        if jid(p) == jid(who) {
            return True;
        }
    }
    return False;
}

impl expenses_of(trip: Trip) -> list[Expense] {
    return [trip ->:Holds:->];
}

impl newest_first(items: list[Expense]) -> list[Expense] {
    return sorted(items, key=lambda (e: Expense) -> float { -e.when });
}

impl expense_for(trip: Trip, expense_id: str) -> Expense {
    found = [e for e in expenses_of(trip) if jid(e) == expense_id];
    if not found {
        raise RemoteRejected(detail="That expense is not in this trip.");
    }
    return found[0];
}

impl payer_of(e: Expense) -> Person {
    return [e ->:PaidBy:->][0];
}

impl shares_of(e: Expense) -> list[Share] {
    return [edge e ->:Share:->];
}

impl share_of(s: Share) -> Person {
    who: Person = [s -->][0];
    return who;
}

impl put_expense(trip: Trip, e: Expense | None, d: Draft) -> Expense {
    target: Expense = Expense(
        what=d.what, cents=d.cents, equal=d.equal, payment=d.payment, when=time.time()
    )
        if e is None
        else e;
    if e is None {
        trip +>:Holds:+> target;
    } else {
        target.what = d.what;
        target.cents = d.cents;
        target.equal = d.equal;
        target.payment = d.payment;
        for p in [edge target ->:PaidBy:->] {
            del p;
        }
        for s in [edge target ->:Share:->] {
            del s;
        }
    }
    target +>:PaidBy:+> d.payer;
    for i in range(len(d.sharers)) {
        target +>:Share(cents=d.parts[i]):+> d.sharers[i];
    }
    return target;
}

impl drop_expense(e: Expense) {
    remove(e);
}

impl paid_in(me: Person, trip: Trip) -> int {
    total = 0;
    for e in expenses_of(trip) {
        for payer in [e ->:PaidBy:->] {
            if jid(payer) == jid(me) {
                total += e.cents;
            }
        }
    }
    return total;
}

impl owed_in(me: Person, trip: Trip) -> int {
    total = 0;
    for e in expenses_of(trip) {
        for s in shares_of(e) {
            if jid(share_of(s)) == jid(me) {
                total += s.cents;
            }
        }
    }
    return total;
}

impl balance_in(me: Person, trip: Trip) -> int {
    return paid_in(me, trip) - owed_in(me, trip);
}
