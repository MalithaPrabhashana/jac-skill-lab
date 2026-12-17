impl today -> str {
    return datetime.date.today().isoformat();
}

impl remind_all(day: str) -> int {
    sent = 0;
    for t in [root.shared --> [?:Trip]] {
        for x in tallies(t) {
            if x.member and -x.balance() > REMIND_OVER {
                remind(x.person, t, -x.balance(), day);
                sent += 1;
            }
        }
    }
    return sent;
}

impl remind(p: Person, t: Trip, cents: int, day: str) {
    for r in reminders_of(p) {
        if trip_of(r) == t {
            r.cents = cents;
            r.day = day;
            return;
        }
    }
    r = p +>:Reminds:+> Reminder(cents=cents, day=day);
    r +>:About:+> t;
}

impl reminders_of(p: Person) -> list[Reminder] {
    return sorted([p ->:Reminds:->], key=lambda (r: Reminder) -> str { r.day }, reverse=True);
}

impl trip_of(r: Reminder) -> Trip {
    return [r ->:About:->][0];
}

impl notice_of(r: Reminder) -> Notice {
    t = trip_of(r);
    return Notice(
        id=jid(r), trip=jid(t), text=f"You owe {show_cents(r.cents)} in {t.name}", day=r.day
    );
}

impl dismiss(p: Person, id: str) {
    r = jobj(id);
    if not isinstance(r, Reminder) or r not in [p ->:Reminds:->] {
        raise RemoteRejected(detail="That reminder is gone already.");
    }
    remove(r);
}

impl daily_reminders {
    found = [root.shared --> [?:Daily]];
    marker = found[0] if found else root.shared ++> Daily();
    day = today();
    if marker.day == day {
        return;
    }
    remind_all(day);
    marker.day = day;
}

impl my_reminders -> list[Notice] {
    return [notice_of(r) for r in reminders_of(me())];
}

impl dismiss_reminder(id: str) -> list[Notice] {
    p = me();
    dismiss(p, id);
    return [notice_of(r) for r in reminders_of(p)];
}
