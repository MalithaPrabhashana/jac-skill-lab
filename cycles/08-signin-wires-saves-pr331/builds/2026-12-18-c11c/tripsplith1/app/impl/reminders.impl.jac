impl owed_reminders(trip_name: str, rows: list[Account]) -> dict[str, str] {
    texts: dict[str, str] = {};
    for a in rows {
        if a.balance < 0 and -a.balance > OWED_OVER_CENTS {
            texts[a.user] = f"You owe {show_cents(-a.balance)} in {trip_name}";
        }
    }
    return texts;
}

impl reminders_of(who: str) -> list[ReminderView] {
    found = find_person(who);
    if found is None {
        return [];
    }
    pending = [found ->:Got:-> [?:Reminder, dismissed == False]];
    newest = sorted(pending, key=lambda (r: Reminder) -> str { r.day }, reverse=True);
    return [ReminderView(id=jid(r), text=r.text, day=r.day) for r in newest];
}

impl mark_dismissed(who: str, id: str) {
    found = jobj(id);
    if isinstance(found, Reminder) {
        r: Reminder = found;
        owners = [r <-:Got:<-];
        if owners and owners[0].user == who {
            r.dismissed = True;
            return;
        }
    }
    raise RemoteRejected(detail="no such reminder is yours");
}

impl daily_reminders {
    today = time.strftime("%Y-%m-%d");
    for trip in [root.shared --> [?:Trip]] {
        tid = jid(trip);
        texts = owed_reminders(trip.name, accounts(charges_of(trip), members_of(trip)));
        for user in texts.keys() {
            found = find_person(user);
            if found is not None {
                if len([found ->:Got:-> [?:Reminder, trip_id == tid, day == today]]) == 0 {
                    found +>:Got:+> Reminder(
                        user=user, text=texts[user], trip_id=tid, day=today, dismissed=False
                    );
                }
            }
        }
    }
}
