"""A trip's ledger: its expenses and payments, each member's balance, settling up, and leaving a trip at zero."""

import time;
import from stdjac { RemoteRejected, jobj, remove }

node Expense {
    has what: str,
        cents: int,
        made: float,
        exact: bool = False;
}

edge Spent: Trip --> Expense {}

edge PaidBy: Expense --> Person {}

edge Share: Expense --> Person {
    has cents: int;
}

node Payment {
    has cents: int,
        made: float;
}

edge Settled: Trip --> Payment {}

edge PaidFrom: Payment --> Person {}

edge PaidTo: Payment --> Person {}

obj Tally {
    has person: Person,
        member: bool,
        paid: int = 0,
        share: int = 0,
        sent: int = 0,
        received: int = 0;

    def balance -> int;
}

obj Split {
    has what: str,
        cents: int,
        payer: Person,
        exact: bool,
        shares: list[tuple[Person, int]];
}

def member_by_id(t: Trip, id: str) -> Person;

def split_of(t: Trip, d: ExpenseDraft) -> Split;

def write_split(e: Expense, s: Split);

def add_expense(p: Person, t: Trip, d: ExpenseDraft) -> Expense;

def expense_in(t: Trip, id: str) -> Expense;

def change_expense(p: Person, t: Trip, id: str, d: ExpenseDraft) -> Expense;

def drop_expense(p: Person, t: Trip, id: str);

def payer_of(e: Expense) -> Person;

def shares_of(e: Expense) -> list[tuple[Person, int]];

def expenses_of(t: Trip) -> list[Expense];

def line_of(e: Expense) -> ExpenseLine;

def add_payment(p: Person, t: Trip, from_id: str, to_id: str, amount: str) -> Payment;

def payment_in(t: Trip, id: str) -> Payment;

def drop_payment(p: Person, t: Trip, id: str);

def payments_of(t: Trip) -> list[Payment];

def sender_of(pay: Payment) -> Person;

def payee_of(pay: Payment) -> Person;

def tallies(t: Trip) -> list[Tally];

def balance_of(t: Trip, p: Person) -> int;

def settle_up(t: Trip) -> list[Transfer];

def view_of(p: Person, t: Trip) -> TripView;

def leave(p: Person, t: Trip);

def:prot trip_view(id: str) -> TripView;

def:prot new_expense(trip: str, draft: ExpenseDraft) -> TripView;

def:prot edit_expense(trip: str, expense: str, draft: ExpenseDraft) -> TripView;

def:prot delete_expense(trip: str, expense: str) -> TripView;

def:prot record_payment(trip: str, from_id: str, to_id: str, amount: str) -> TripView;

def:prot delete_payment(trip: str, payment: str) -> TripView;

def:prot leave_trip(id: str);
