impl me -> str {
    return caller();
}

impl my_trips -> list[TripCard] {
    return [card_of(t) for t in trips_of(caller())];
}

impl start_trip(name: str, currency: str) -> str {
    return jid(create_trip(caller(), name, currency));
}

impl join_trip(code: str) -> str {
    return jid(join_by_code(caller(), code));
}

impl trip_detail(id: str) -> TripView {
    return view_of(caller(), id);
}

impl leave_trip(id: str) {
    quit_trip(caller(), id);
}

impl trip_expenses(id: str) -> list[ExpenseView] {
    return expenses_of(caller(), id);
}

impl add_expense(
    trip_id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> str {
    return record_expense(caller(), trip_id, title, amount, payer, split, lines);
}

impl edit_expense(
    id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) {
    revise_expense(caller(), id, title, amount, payer, split, lines);
}

impl delete_expense(id: str) {
    remove_expense(caller(), id);
}

impl trip_accounts(id: str) -> TripAccounts {
    return accounts_of(caller(), id);
}

impl pay(trip_id: str, payer: str, payee: str, amount: str) -> str {
    return record_payment(caller(), trip_id, payer, payee, amount);
}

impl my_reminders -> list[ReminderView] {
    return reminders_of(caller());
}

impl dismiss_reminder(id: str) {
    mark_dismissed(caller(), id);
}
