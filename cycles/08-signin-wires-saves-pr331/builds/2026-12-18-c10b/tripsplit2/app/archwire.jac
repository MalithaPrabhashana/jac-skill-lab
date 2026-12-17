graph layers {
    model | money | trips | api | web | pages.layout | pages.index | pages.signin | pages.trip;
}

graph spaces {
    space server: native { api | trips; }
    space site: browser { entry web; pages.*; }

    app tripsplit { run server; serve site; }
}

graph import {
    model ++> [
        api { Me, TripSummary, TripView, ExpenseDraft, ReminderView },
        trips {
            TripSummary,
            TripView,
            MemberView,
            ExpenseView,
            ShareView,
            ExpenseDraft,
            PaymentView,
            BalanceView,
            Transfer,
            ReminderView,
        },
        pages.layout { Me },
        pages.index { TripSummary, ReminderView },
        pages.trip { TripView, ExpenseView, ExpenseDraft, Transfer },
    ]
    money ++> [
        trips { fmt_cents, parse_cents, split_equal, settle },
        pages.trip { fmt_cents, parse_cents, split_equal },
    ]
    trips ++> api {
        Registry,
        Problem,
        email_of,
        name_of,
        trips_of,
        create_trip,
        join_trip,
        leave_trip,
        trip_view,
        add_expense,
        edit_expense,
        delete_expense,
        record_payment,
        delete_payment,
        send_reminders,
        reminders_of,
        dismiss_reminder,
    }
    api ++> [
        pages.layout { whoami },
        pages.index { my_trips, new_trip, join_by_code, my_reminders, dismiss },
        pages.trip {
            get_trip,
            leave,
            new_expense,
            change_expense,
            drop_expense,
            new_payment,
            drop_payment,
        },
    ]
}
