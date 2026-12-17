impl registry -> Registry {
    found = [root.shared --> [?:Registry]];
    if len(found) > 0 {
        return found[0];
    }
    return root.shared ++> Registry();
}

impl whoami -> Me {
    user = caller();
    return Me(user=user, email=email_of(user), name=name_of(user));
}

impl my_trips -> list[TripSummary] {
    with guard {
        return trips_of(registry(), caller());
    }
}

impl new_trip(name: str, currency: str) -> TripSummary {
    with guard {
        try {
            return create_trip(registry(), caller(), name, currency);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl join_by_code(code: str) -> TripSummary {
    with guard {
        try {
            return join_trip(registry(), caller(), code);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl leave(trip_id: str) -> bool {
    with guard {
        try {
            leave_trip(registry(), caller(), trip_id);
            return True;
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl get_trip(trip_id: str) -> TripView {
    with guard {
        try {
            return trip_view(registry(), caller(), trip_id);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl new_expense(trip_id: str, draft: ExpenseDraft) -> TripView {
    with guard {
        try {
            return add_expense(registry(), caller(), trip_id, draft);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl change_expense(expense_id: str, draft: ExpenseDraft) -> TripView {
    with guard {
        try {
            return edit_expense(registry(), caller(), expense_id, draft);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl drop_expense(expense_id: str) -> TripView {
    with guard {
        try {
            return delete_expense(registry(), caller(), expense_id);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl new_payment(trip_id: str, from_user: str, to_user: str, amount: str) -> TripView {
    with guard {
        try {
            return record_payment(registry(), caller(), trip_id, from_user, to_user, amount);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl drop_payment(payment_id: str) -> TripView {
    with guard {
        try {
            return delete_payment(registry(), caller(), payment_id);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl my_reminders -> list[ReminderView] {
    with guard {
        return reminders_of(registry(), caller());
    }
}

impl dismiss(reminder_id: str) -> list[ReminderView] {
    with guard {
        try {
            return dismiss_reminder(registry(), caller(), reminder_id);
        } except Problem as e {
            raise RemoteRejected(detail=str(e));
        }
    }
}

impl daily_reminders {
    with guard {
        sent = send_reminders(registry(), time.strftime("%Y-%m-%d", time.localtime()));
        if sent > 0 {
            print(f"tripsplit: sent {sent} reminders");
        }
    }
}
