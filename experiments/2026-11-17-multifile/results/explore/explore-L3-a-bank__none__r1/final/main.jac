import from accounts.account { Account }
import from core.errors { InsufficientFundsError }
import from services.transfers { deposit, withdraw, transfer }
import from storage.registry { add_account, get_account }
import from reports.statement { build_statement }

def main {
    alice = Account(id="acc-1", owner="Alice");
    bob = Account(id="acc-2", owner="Bob");
    add_account(alice);
    add_account(bob);

    deposit(alice, 10000, note="paycheck");
    deposit(bob, 2000, note="gift");
    transfer(alice, bob, 2500, note="rent share");
    withdraw(bob, 500, note="groceries");

    try {
        withdraw(bob, 1000000, note="too much");
    } except InsufficientFundsError as e {
        print(f"Caught expected error: {e.message}");
    }

    print(build_statement(get_account("acc-2")));
}

with entry:__main__ {
    main();
}
