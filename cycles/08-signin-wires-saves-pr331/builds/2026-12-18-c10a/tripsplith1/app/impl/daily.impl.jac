impl remind_trip(trip: Trip, day: str) -> int {
    sent = 0;
    for p in members_of(trip) {
        net = balance_in(p, trip);
        if net < -2000 {
            for m in [edge p ->:Member:-> trip] {
                if m.notified != day {
                    m.notified = day;
                    p +>:Notice:+> Reminder(
                        text=f"You owe {fmt_cents(-net)} in {trip.name}", trip_id=jid(trip), day=day
                    );
                    sent += 1;
                }
            }
        }
    }
    return sent;
}

impl daily_reminders {
    day = time.strftime("%Y-%m-%d");
    for trip in [root.shared --> [?:Trip]] {
        remind_trip(trip, day);
    }
}
