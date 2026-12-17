graph layers {
    """The server: the money rules, the kept graph of people and trips, and the endpoints."""
    layer server { money | ledger | trips; }

    """What a browser shows: the entry, the pages and their parts."""
    layer web { site | pages.* | ui.*; }

    model;
}

graph spaces {
    space api: native { trips | ledger | money; }
    space web: browser { entry site; pages.* | ui.*; }

    app tripsplit { run api; serve web; }
}

graph import {
    edge Shapes: model --> server | web;
    edge Served: server --> web;

    model ++> ledger { money_text }
    model ++> money { cents_of }
    money ++> ledger { parse_amount, split_equal, settle_up, MAX_CENTS }
    model ++> trips {
        Me,
        TripCard,
        TripView,
        MemberView,
        ExpenseView,
        ShareView,
        PaymentView,
        TransferView,
        ReminderView,
    }
    model ++> pages.index { Me }
    model ++> pages.trip { TripView, ExpenseView, money_text }
    model ++> ui.expense { TripView, ExpenseView, money_text, cents_of }
    model ++> ui.home { Me, TripCard, ReminderView, money_text }
    ledger ++> trips {
        Person,
        Trip,
        person_for,
        members_of,
        balances_of,
        trips_of,
        new_trip,
        join_by_code,
        trip_for,
        leave,
        Expense,
        expenses_of,
        payer_of,
        shares_of,
        tallies_of,
        add_expense,
        edit_expense,
        delete_expense,
        payments_of,
        sender_of,
        receiver_of,
        settle_plan,
        add_payment,
        delete_payment,
        remind_debtors,
        reminders_of,
        dismiss,
    }
    trips ++> pages.index { me }
    trips ++> pages.trip { trip, leave_trip, remove_expense }
    trips ++> ui.expense { save_expense }
    ui.expense ++> pages.trip { ExpenseForm }
    ui.balances ++> pages.trip { Balances }
    model ++> ui.balances { TripView, TransferView, PaymentView, money_text }
    trips ++> ui.balances { record_payment, remove_payment }
    trips ++> ui.home { my_trips, create_trip, join_trip, my_reminders, dismiss_reminder }
    ui.auth ++> pages.index { AuthForm }
    ui.home ++> pages.index { Home }
}
