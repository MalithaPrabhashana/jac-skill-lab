graph layers {
    model | money | views | api | reminders | web | pages.index | pages.trip | pages.layout;
}

graph spaces {
    space backend: native { api | reminders; }
    space site: browser { entry web; pages.*; }

    app tripsplit { run backend; serve site; }
}

graph import {
    model ++> api { Account, Trip, Expense, Payment, Member, Holds, Recorded, guard }
    model ++> reminders { Account, Trip, Reminder, Notice, guard }
    money ++> api {
        Line,
        Row,
        books,
        Share,
        parse_cents,
        format_cents,
        plan_shares,
        fewest_payments,
    }
    money ++> reminders { format_cents }
    views ++> api { Outcome, TripCard, TripView, ExpenseRow, MemberRow, TransferRow, PaymentRow }
    views ++> reminders { Outcome, ReminderRow }
    views ++> pages.index { TripCard, ReminderRow }
    views ++> pages.trip { TripView }
    api ++> reminders { books_of, members_of }
    api ++> pages.index { my_trips, create_trip, join_trip }
    api ++> pages.trip {
        trip_view,
        leave_trip,
        add_expense,
        edit_expense,
        delete_expense,
        record_payment,
    }
    reminders ++> pages.index { my_reminders, dismiss_reminder }
    include api ++> reminders { make_trip, join_by_code, trip_named, make_expense, make_payment }
}
