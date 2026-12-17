graph layers {
    money | ledger | api | web | ui.signin | pages.index | pages.trip;
}

graph spaces {
    space server: native { ledger | api; }
    space site: browser { entry web; ui.* | pages.*; }

    app tripsplit { run server; serve site; }
}

graph import {
    money ++> api { parse_amount, shares_for, settle }
    money ++> pages.trip { format_cents }
    ledger ++> api {
        Trip,
        Expense,
        display_name,
        drop_membership,
        join_by_code,
        members_of,
        member_users,
        name_of,
        new_trip,
        person_of,
        trip_for,
        trips_of,
        claim_email,
        expenses_of,
        expense_of,
        add_expense,
        add_payment,
        remove_expense,
        balances_of,
        breakdown_of,
    }
    include ledger ++> api { notes_of, dismiss }
    money ++> ledger { format_cents }
    api ++> web { me }
    api ++> ui.signin { set_email }
    api ++> pages.index {
        my_trips,
        create_trip,
        join_trip,
        my_reminders,
        dismiss_reminder,
        TripCard,
        ReminderRow,
    }
    api ++> pages.trip {
        trip_view,
        leave_trip,
        expenses_of_trip,
        save_expense,
        delete_expense,
        balances_of_trip,
        settle_up,
        record_payment,
        TripView,
        ExpenseRow,
        BalanceRow,
        PaymentRow,
    }
    ui.signin ++> web { SignIn }
}
