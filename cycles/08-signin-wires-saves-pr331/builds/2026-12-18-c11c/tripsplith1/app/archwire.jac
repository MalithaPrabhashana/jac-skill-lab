graph layers {
    model
        | ledger
        | trips
        | expenses
        | statement
        | reminders
        | api
        | pages.layout
        | pages.index
        | pages.trip;
}

graph spaces {
    space server: native { api | trips | expenses | statement | reminders | ledger; }
    space site: browser { pages.*; }

    app tripsplit { run server; serve site; }
}

graph import {
    model ++> ledger { Trip, Holds, Expense, ShareLine }
    model ++> trips { Person, Trip, Member, TripCard, TripView }
    ledger ++> trips { balances, charges_of, show_cents }
    model ++> expenses { Trip, Holds, Expense, ShareLine, ExpenseView }
    trips ++> expenses { trip_of, is_member, members_of }
    ledger ++> expenses { parse_cents, plan_shares, show_cents }
    include trips ++> expenses { create_trip, join_by_code }
    include ledger ++> expenses { balances, charges_of }
    model ++> statement { AccountLine, SettleLine, TripAccounts }
    ledger ++> statement { accounts, settle, charges_of, show_cents }
    trips ++> statement { trip_of, members_of }
    model ++> reminders { Trip, Got, Reminder, ReminderView }
    trips ++> reminders { find_person, members_of }
    ledger ++> reminders { Account, accounts, charges_of, show_cents }
    include trips ++> reminders { create_trip, join_by_code }
    include expenses ++> reminders { record_expense }
    include model ++> reminders { ShareLine }
    trips ++> api { create_trip, join_by_code, trips_of, card_of, view_of, quit_trip }
    expenses ++> api { expenses_of, record_expense, revise_expense, remove_expense, record_payment }
    statement ++> api { accounts_of }
    reminders ++> api { reminders_of, mark_dismissed }
    model ++> api { TripCard, TripView, ExpenseView, ShareLine, TripAccounts, ReminderView }
    api ++> pages.layout { me }
    api ++> pages.index { my_trips, start_trip, join_trip, my_reminders, dismiss_reminder }
    model ++> pages.index { TripCard, ReminderView }
    api ++> pages.trip {
        trip_detail,
        leave_trip,
        trip_expenses,
        add_expense,
        edit_expense,
        delete_expense,
        trip_accounts,
        pay,
    }
    model ++> pages.trip { ExpenseView, ShareLine, AccountLine, SettleLine }
}
