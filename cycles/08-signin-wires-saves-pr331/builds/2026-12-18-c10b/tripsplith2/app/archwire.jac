graph layers {
    account | model | money | signup | trips | web | pages.index | pages.trip | pages.layout;
}

graph spaces {
    space api: native { account | trips; }
    space site: browser { entry web; pages.*; }

    app tripsplit { run api; serve site; }
}

graph import {
    signup ++> pages.index { username_for }
    model ++> trips { TripRow, TripView, MemberRow, ExpenseRow, ShareRow, BalanceRow, NoticeRow }
    model ++> money { Transfer }
    money ++> trips { Entry, balances, parse_cents, split_equal, exact_problem, settle, cents_text }
    model ++> pages.index { TripRow, NoticeRow }
    trips ++> pages.index { my_trips, create_trip, join_trip, my_reminders, dismiss_reminder }
    trips ++> pages.trip {
        trip_detail,
        leave_trip,
        add_expense,
        edit_expense,
        delete_expense,
        record_payment,
    }
    money ++> pages.trip { cents_text }
    signup ++> pages.trip { shown_as }
}
