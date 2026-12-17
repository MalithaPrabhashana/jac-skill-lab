impl whoami -> str {
    return email_of(caller());
}

impl my_home -> Home {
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

impl get_trip(trip_id: str) -> TripView {
    return view_trip(caller(), trip_id);
}

impl add_expense(
    trip_id: str, what: str, amount: str, payer: str, sharers: list[str], exact: list[str] = []
) -> str {
    return jid(record_expense(caller(), trip_id, what, amount, payer, sharers, exact));
}

impl edit_expense(
    expense_id: str, what: str, amount: str, payer: str, sharers: list[str], exact: list[str] = []
) -> bool {
    change_expense(caller(), expense_id, what, amount, payer, sharers, exact);
    return True;
}

impl delete_expense(expense_id: str) -> bool {
    drop_expense(caller(), expense_id);
    return True;
}

impl add_payment(trip_id: str, from_id: str, to_id: str, amount: str) -> str {
    return jid(record_payment(caller(), trip_id, from_id, to_id, amount));
}

impl delete_payment(payment_id: str) -> bool {
    drop_payment(caller(), payment_id);
    return True;
}

impl dismiss_reminder(reminder_id: str) -> bool {
    dismiss(caller(), reminder_id);
    return True;
}

impl remind_daily {
    daily_reminders(time.strftime("%Y-%m-%d", time.localtime()));
}
