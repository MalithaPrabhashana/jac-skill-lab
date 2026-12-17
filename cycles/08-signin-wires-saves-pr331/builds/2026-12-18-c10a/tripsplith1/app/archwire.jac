graph layers {
    views
        | model
        | money
        | ledger
        | api
        | daily
        | ui.auth
        | pages.layout
        | pages.index
        | pages.trip;
}

graph spaces {
    space server: native { model | money | ledger | api | daily; }
    space site: browser { entry pages.layout; pages.* | ui.*; }

    app tripsplit { run server; serve site; }
}

graph import {
    views ++> api {
        Profile,
        TripRow,
        TripView,
        MemberLine,
        ExpenseLine,
        ShareLine,
        Settlement,
        NoticeLine,
    }
    views ++> ui.auth | pages.layout { Profile }
    views ++> pages.index { TripRow, NoticeLine }
    views ++> pages.trip { TripView, ExpenseLine, Settlement }
    model ++> ledger { Person, Trip, Expense, Is, Member, Holds, PaidBy, Share }
    model ++> api { Person, Trip, Listed, Member, Expense, Notice }
    model ++> daily { Trip, Member, Notice, Reminder }
    include model ++> daily { Person }
    money ++> api { split_equal, split_exact_ok, parse_cents, fmt_cents, settle_plan, Transfer }
    money ++> daily { fmt_cents }
    include money ++> ledger { split_equal, settle_plan, Transfer }
    include money ++> daily { split_equal }
    ledger ++> api {
        my_person,
        me_now,
        trip_for,
        trips_of,
        members_of,
        is_member,
        paid_in,
        owed_in,
        balance_in,
        expenses_of,
        newest_first,
        expense_for,
        payer_of,
        shares_of,
        share_of,
        put_expense,
        drop_expense,
        Draft,
    }
    ledger ++> daily { members_of, balance_in }
    include ledger ++> daily { put_expense, Draft }
    api ++> ui.auth | pages.layout { ensure_me }
    api ++> pages.index { my_trips, create_trip, join_trip, my_reminders, dismiss_reminder }
    api ++> pages.trip { trip_page, leave_trip, save_expense, delete_expense, record_payment }
    ui.auth ++> pages.layout { AuthForm }
}
