impl daily_reminders {
    with guard {
        for t in [root.shared --> [?:Trip]] {
            sync_trip(t);
        }
    }
}

impl now_us -> int {
    return int(time.time() * 1000000);
}

impl find_account(who: str) -> Account | None {
    found = [root.shared --> [?:Account, username == who]];
    return found[0] if found else None;
}

impl sync_trip(t: Trip) {
    tid = jid(t);
    for row in books_of(t) {
        acct = find_account(row.user);
        if acct is not None {
            pending = [r for r in [acct ->:Notice:->] if r.trip_id == tid];
            owed = -row.balance;
            if owed > 2000 {
                text = f"You owe {format_cents(owed)} in {t.name}";
                if pending {
                    pending[0].text = text;
                    pending[0].cents = owed;
                } else {
                    acct +>:Notice:+> Reminder(trip_id=tid, cents=owed, text=text, stamp=now_us());
                }
            } else {
                for r in pending {
                    remove(r);
                }
            }
        }
    }
}

impl still_in(trip_id: str, who: str) -> bool {
    t = jobj(trip_id);
    if not isinstance(t, Trip) {
        return False;
    }
    return who in members_of(t);
}

impl reminder_named(reminder_id: str) -> Reminder {
    found = jobj(reminder_id);
    if not isinstance(found, Reminder) {
        raise ValueError("That reminder is no longer there.");
    }
    return found;
}

impl reminders_view(who: str) -> list[ReminderRow] {
    acct = find_account(who);
    if acct is None {
        return [];
    }
    mine = [r for r in [acct ->:Notice:->] if still_in(r.trip_id, who)];
    newest = sorted(mine, key=lambda (r: Reminder) -> int { -r.stamp });
    return [ReminderRow(id=jid(r), trip_id=r.trip_id, text=r.text, cents=r.cents) for r in newest];
}

impl dismiss_for(who: str, reminder_id: str) {
    r = reminder_named(reminder_id);
    owners = [r <-:Notice:<-];
    if len(owners) == 0 or owners[0].username != who {
        raise PermissionError("That reminder is not yours.");
    }
    remove(r);
}

impl my_reminders -> list[ReminderRow] {
    return reminders_view(caller());
}

impl dismiss_reminder(reminder_id: str) -> Outcome {
    who = caller();
    try {
        with guard {
            dismiss_for(who, reminder_id);
        }
        return Outcome(ok=True);
    } except (ValueError, PermissionError) as e {
        return Outcome(ok=False, message=str(e));
    }
}
