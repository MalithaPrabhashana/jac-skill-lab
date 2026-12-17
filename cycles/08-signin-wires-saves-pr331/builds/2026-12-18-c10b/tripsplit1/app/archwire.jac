graph layers {
    money
        | views
        | ledger
        | web
        | pages.index
        | pages.trip
        | pages.signin
        | pages.layout
        | ui.expense_form;
}

graph spaces {
    space api: native { ledger; }
    space site: browser { entry web; pages.* | ui.*; }

    app tripsplit { run api; serve site; }
}

graph import {
    money ++> ledger | ui.expense_form { show_cents, parse_cents, equal_split }
    money ++> ledger { settle }
    ui.expense_form ++> pages.trip { ExpenseForm }
    views ++> ledger {
        TripCard,
        HomeView,
        MemberView,
        TripView,
        EntryView,
        ShareView,
        TransferView,
        ReminderView,
    }
    views ++> [
        pages.index { HomeView },
        pages.trip { TripView },
        ui.expense_form { MemberView, EntryView },
    ]
    ledger ++> [
        pages.index { home, currencies, create_trip, join_trip, dismiss_reminder },
        pages.trip { open_trip, leave_trip, delete_entry, pay },
        ui.expense_form { add_expense, edit_expense },
        pages.layout { whoami },
        pages.signin { account_for },
    ]
}
