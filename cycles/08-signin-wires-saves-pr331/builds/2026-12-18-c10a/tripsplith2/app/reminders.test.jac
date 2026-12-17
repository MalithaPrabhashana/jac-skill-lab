test "a member who owes more than 20.00 gets a reminder with the amount and the trip" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "50.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    notes = reminders_view("ben");
    assert len(notes) == 1;
    assert notes[0].text == "You owe 25.00 in Lisbon 2027";
    assert len(reminders_view("ana")) == 0;
}

test "exactly 20.00 owed is not more than 20.00, so no reminder" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "40.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    assert len(reminders_view("ben")) == 0;
}

test "a daily run updates the open reminder instead of adding another" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "50.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    daily_reminders();
    make_expense("ana", id, "Taxi", "20.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    notes = reminders_view("ben");
    assert len(notes) == 1;
    assert notes[0].text == "You owe 35.00 in Lisbon 2027";
}

test "paying back removes the reminder at the next daily run" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "50.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    make_payment("ben", id, "ben", "ana", "25.00");
    daily_reminders();
    assert len(reminders_view("ben")) == 0;
}

test "a dismissed reminder is gone, and comes back at the next run while still owed" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "50.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    rid = reminders_view("ben")[0].id;
    dismiss_for("ben", rid);
    assert len(reminders_view("ben")) == 0;
    daily_reminders();
    assert len(reminders_view("ben")) == 1;
}

test "a person cannot dismiss someone else's reminder" {
    id = make_trip("ana", "Lisbon 2027", "EUR");
    nobody: dict[str, str] = {};
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "50.00", "ana", "equal", ["ana", "ben"], nobody);
    daily_reminders();
    rid = reminders_view("ben")[0].id;
    refused = False;
    try {
        dismiss_for("ana", rid);
    } except PermissionError {
        refused = True;
    }
    assert refused;
    assert len(reminders_view("ben")) == 1;
}
