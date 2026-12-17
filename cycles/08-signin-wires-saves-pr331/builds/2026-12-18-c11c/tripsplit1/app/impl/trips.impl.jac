impl me_of(p: Person) -> Me {
    return Me(user=p.user, email=p.email, name=p.name);
}

impl card_of(p: Person, t: Trip) -> TripCard {
    return TripCard(
        id=jid(t),
        name=t.name,
        currency=t.currency,
        members=len(members_of(t)),
        mine=balances_of(t).get(p.user, 0),
    );
}

impl expense_view(x: Expense) -> ExpenseView {
    return ExpenseView(
        id=jid(x),
        what=x.what,
        amount=x.amount,
        payer=payer_of(x).user,
        when=when_text(x.created),
        exact=x.exact,
        shares=[ShareView(user=q.user, cents=c) for (q, c) in shares_of(x)],
    );
}

impl view_of(p: Person, t: Trip) -> TripView {
    current = members_of(t);
    expenses = expenses_of(t);
    payments = payments_of(t);
    people = list(current);
    for x in expenses {
        for q in [payer_of(x)] + [q for (q, _) in shares_of(x)] {
            if q not in people {
                people.append(q);
            }
        }
    }
    for y in payments {
        for q in [sender_of(y), receiver_of(y)] {
            if q not in people {
                people.append(q);
            }
        }
    }
    tallies = tallies_of(t);
    members = [
        MemberView(
            user=q.user,
            name=q.name,
            email=q.email,
            paid=tallies[q.user].paid,
            owes=tallies[q.user].owes,
            balance=tallies[q.user].paid - tallies[q.user].owes,
            current=q in current,
        )
        for q in people
        if q in current or tallies[q.user].paid != tallies[q.user].owes
    ];
    return TripView(
        id=jid(t),
        name=t.name,
        currency=t.currency,
        code=t.code,
        me=p.user,
        members=members,
        expenses=[expense_view(x) for x in expenses],
        payments=[
            PaymentView(
                id=jid(y),
                sender=sender_of(y).user,
                receiver=receiver_of(y).user,
                amount=y.amount,
                when=when_text(y.created),
            )
            for y in payments
        ],
        transfers=[TransferView(sender=a, receiver=b, cents=c) for (a, b, c) in settle_plan(t)],
    );
}

impl me -> Me {
    with writing {
        return me_of(person_for(caller()));
    }
}

impl my_trips -> list[TripCard] {
    with writing {
        p = person_for(caller());
        return [card_of(p, t) for t in trips_of(p)];
    }
}

impl create_trip(name: str, currency: str) -> str {
    with writing {
        return jid(new_trip(person_for(caller()), name, currency));
    }
}

impl join_trip(code: str) -> str {
    with writing {
        return jid(join_by_code(person_for(caller()), code));
    }
}

impl trip(id: str) -> TripView {
    with writing {
        p = person_for(caller());
        return view_of(p, trip_for(p, id));
    }
}

impl leave_trip(id: str) -> bool {
    with writing {
        p = person_for(caller());
        leave(p, trip_for(p, id));
        return True;
    }
}

impl save_expense(
    id: str,
    expense: str,
    what: str,
    amount: str,
    payer: str,
    among: list[str],
    exact: dict[str, str],
) -> TripView {
    with writing {
        p = person_for(caller());
        t = trip_for(p, id);
        if expense == "" {
            add_expense(t, what, amount, payer, among, exact);
        } else {
            edit_expense(t, expense, what, amount, payer, among, exact);
        }
        return view_of(p, t);
    }
}

impl remove_expense(id: str, expense: str) -> TripView {
    with writing {
        p = person_for(caller());
        t = trip_for(p, id);
        delete_expense(t, expense);
        return view_of(p, t);
    }
}

impl when_text(at: float) -> str {
    return time.strftime("%d %b %Y", time.localtime(at));
}

impl record_payment(id: str, sender: str, receiver: str, amount: str) -> TripView {
    with writing {
        p = person_for(caller());
        t = trip_for(p, id);
        add_payment(t, sender, receiver, amount);
        return view_of(p, t);
    }
}

impl remove_payment(id: str, payment: str) -> TripView {
    with writing {
        p = person_for(caller());
        t = trip_for(p, id);
        delete_payment(t, payment);
        return view_of(p, t);
    }
}

impl remind_daily {
    with writing {
        remind_debtors(str(date.today()));
    }
}

impl reminder_views(p: Person) -> list[ReminderView] {
    return [ReminderView(id=jid(r), text=r.text, trip=r.trip) for r in reminders_of(p)];
}

impl my_reminders -> list[ReminderView] {
    with writing {
        return reminder_views(person_for(caller()));
    }
}

impl dismiss_reminder(id: str) -> list[ReminderView] {
    with writing {
        p = person_for(caller());
        dismiss(p, id);
        return reminder_views(p);
    }
}
