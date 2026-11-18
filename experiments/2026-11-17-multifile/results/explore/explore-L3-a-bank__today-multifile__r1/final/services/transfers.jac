"""Deposit, withdraw, and transfer operations against the account registry."""

import from core.money { Money }
import from core.errors { InsufficientFundsError, FrozenAccountError }
import from accounts.transactions { Transaction, TxKind }
import from storage.registry { get_account }

def deposit(account_id: str, amount: Money) {
    account = get_account(account_id);
    if account.frozen {
        raise FrozenAccountError(message=f"account '{account_id}' is frozen");
    }
    account.balance = account.balance.add(amount);
    account.transactions.append(Transaction(kind=TxKind.DEPOSIT, amount=amount));
}

def withdraw(account_id: str, amount: Money) {
    account = get_account(account_id);
    if account.frozen {
        raise FrozenAccountError(message=f"account '{account_id}' is frozen");
    }
    if account.balance.cents < amount.cents {
        raise InsufficientFundsError(message=f"account '{account_id}' has insufficient funds");
    }
    account.balance = account.balance.subtract(amount);
    account.transactions.append(Transaction(kind=TxKind.WITHDRAWAL, amount=amount));
}

def transfer(from_id: str, to_id: str, amount: Money) {
    source = get_account(from_id);
    dest = get_account(to_id);
    if source.frozen {
        raise FrozenAccountError(message=f"account '{from_id}' is frozen");
    }
    if dest.frozen {
        raise FrozenAccountError(message=f"account '{to_id}' is frozen");
    }
    if source.balance.cents < amount.cents {
        raise InsufficientFundsError(message=f"account '{from_id}' has insufficient funds");
    }
    source.balance = source.balance.subtract(amount);
    dest.balance = dest.balance.add(amount);
    source.transactions.append(Transaction(kind=TxKind.TRANSFER_OUT, amount=amount, note=f"to {to_id}"));
    dest.transactions.append(Transaction(kind=TxKind.TRANSFER_IN, amount=amount, note=f"from {from_id}"));
}
