"""A small banking system demo: open accounts, move money, print a statement."""

import from core.money { Money, format_money }
import from core.errors { InsufficientFundsError }
import from accounts.account { Account }
import from storage.registry { add_account, get_account }
import from services.transfers { deposit, withdraw, transfer }
import from reports.statement { build_statement }

with entry:__main__ {
    add_account(Account(id="alice", owner="Alice"));
    add_account(Account(id="bob", owner="Bob"));
    add_account(Account(id="carol", owner="Carol"));

    deposit("alice", Money(cents=50000));
    deposit("bob", Money(cents=10000));
    withdraw("alice", Money(cents=5000));
    transfer("alice", "carol", Money(cents=12500));

    try {
        withdraw("bob", Money(cents=1000000));
    } except InsufficientFundsError as e {
        print(f"Caught error: {e.message}");
    }

    print();
    print(build_statement(get_account("alice")));
    print(f"\nBob's balance: {format_money(get_account('bob').balance)}");
}
