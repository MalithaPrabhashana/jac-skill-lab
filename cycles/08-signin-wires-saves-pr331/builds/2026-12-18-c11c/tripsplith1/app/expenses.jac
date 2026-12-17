"""Expenses and payments in a trip: adding, editing, deleting and recording them.

Any member of the trip may change any of its expenses and payments. Money is checked by the ledger's rules."""

import time;
import from stdjac { jobj, remove, RemoteRejected }

def expense_of(who: str, id: str) -> Expense;

def expense_view(e: Expense) -> ExpenseView;

def expenses_of(who: str, trip_id: str) -> list[ExpenseView];

def plan_expense(
    trip: Trip, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> tuple[str, int, dict[str, int]];

def record_expense(
    who: str, trip_id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> str;

def revise_expense(
    who: str, id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
);

def remove_expense(who: str, id: str);

def record_payment(who: str, trip_id: str, payer: str, payee: str, amount: str) -> str;
