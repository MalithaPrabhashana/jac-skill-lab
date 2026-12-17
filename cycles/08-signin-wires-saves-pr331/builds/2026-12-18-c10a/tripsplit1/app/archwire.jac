graph layers {
    """What Tripsplit keeps and the rules it keeps them by, apart from any server or page."""
    layer core { ident | money | model | ledger; }

    api;

    """What the browser shows: the entry and the pages."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { api; }
    space site: browser { entry web; pages.* | ui.*; }

    app tripsplit { run api; serve site; }
}

graph import {
    edge Core: core --> api | site;
    edge Served: api --> site;

    ident ++> ledger { email_of }
    ident ++> api { email_of }
    ident ++> pages.signin { username_for, valid_email }
    model ++> ledger {
        TripSummary,
        MemberView,
        TripView,
        Home,
        ShareView,
        ExpenseView,
        PaymentView,
        Transfer,
        ReminderView,
    }
    money ++> ledger { parse_cents, split_equal, check_shares, settle, fmt_cents }
    model ++> api { TripView, Home }
    ledger ++> api {
        home_of,
        new_trip,
        join_by_code,
        leave,
        view_trip,
        record_expense,
        change_expense,
        drop_expense,
        record_payment,
        drop_payment,
        daily_reminders,
        dismiss,
    }
    model ++> pages.index { Home }
    model ++> pages.trip { TripView, Transfer }
    money ++> pages.index { fmt_cents }
    money ++> pages.trip { fmt_cents, cents_or }
    api ++> pages.index { my_home, create_trip, join_trip, dismiss_reminder }
    api ++> pages.trip { get_trip, leave_trip, delete_expense, add_payment, delete_payment }
    api ++> ui.expense_form { add_expense, edit_expense }
    model ++> ui.expense_form { MemberView, ExpenseView }
    money ++> ui.expense_form { fmt_cents, cents_or, split_equal }
    ui.expense_form ++> pages.trip { ExpenseForm }
}
