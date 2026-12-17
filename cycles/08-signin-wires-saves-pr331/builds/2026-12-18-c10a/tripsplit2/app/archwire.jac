graph layers {
    """What the server and the pages both use: the records the server sends, and money to the cent."""
    layer shared { views | money; }
    """The server: people, their trips, each trip's ledger, the home page's calls and the daily reminders."""
    layer server { people | trips | ledger | home | reminders; }
    """The pages and the parts they are made of."""
    layer site { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { people | trips | ledger | home | reminders; }
    space site: browser { entry web; pages.* | ui.*; }

    app tripsplit { run api; serve site; }
}

graph import {
    edge Shared: shared --> server | site;
    edge Serves: server --> site;

    views ++> people | ui.shell { Profile }
    views ++> home { TripCard }
    views ++> pages.index { TripCard, Notice }
    views ++> reminders { Notice }
    views ++> ledger {
        TripView,
        MemberLine,
        ExpenseLine,
        ShareLine,
        ExpenseDraft,
        BalanceLine,
        Transfer,
        PaymentLine,
    }
    views ++> ui.expense_form { MemberLine, ExpenseLine, ExpenseDraft, TripView }
    views ++> pages.trip { TripView, ExpenseLine, PaymentLine }
    money ++> ledger { parse_cents, show_cents, split_equal, settle }
    money ++> ui.expense_form { show_cents, cents_in, split_equal }
    money ++> pages.trip | pages.index { show_cents }
    money ++> reminders { show_cents }
    people ++> ledger | home | reminders { Person, me }
    people ++> trips { Person }
    include people ++> trips | ledger | reminders { person_of }
    people ++> ui.shell { profile }
    people ++> pages.signup { save_profile }
    trips ++> ledger { Trip, Member, members_of, trip_for, shown_code }
    include trips ++> ledger { new_trip, join_by_code, is_member, trips_of }
    trips ++> home { Trip, members_of, trips_of, new_trip, join_by_code }
    trips ++> pages.index { currencies }
    trips ++> reminders { Trip }
    include trips ++> reminders { new_trip, join_by_code }
    ledger ++> home { balance_of }
    ledger ++> reminders { tallies }
    include ledger ++> reminders { add_expense }
    include views ++> reminders { ExpenseDraft }
    ledger ++> pages.trip { trip_view, leave_trip, delete_expense, record_payment, delete_payment }
    ledger ++> ui.expense_form { new_expense, edit_expense }
    home ++> pages.index { create_trip, join_trip, my_trips }
    reminders ++> pages.index { my_reminders, dismiss_reminder }
    ui.expense_form ++> pages.trip { ExpenseForm }
    ui.shell ++> pages.index | pages.trip { Shell }
    ui.say ++> pages.signin | pages.signup { said }
}
