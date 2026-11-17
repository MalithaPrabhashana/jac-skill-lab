import from core.money { Money }
import from core.errors { InsufficientFundsError, FrozenAccountError }
import from accounts.account { Account }
import from accounts.transactions { Transaction, TransactionKind }

def deposit(account: Account, amount_cents: int, note: str = "") {
    if account.frozen {
        raise FrozenAccountError(account_id=account.id, message=f"Account {account.id} is frozen");
    }
    account.balance = account.balance.add(Money(cents=amount_cents));
    account.transactions.append(Transaction(kind=TransactionKind.DEPOSIT, amount_cents=amount_cents, note=note));
}

def withdraw(account: Account, amount_cents: int, note: str = "") {
    if account.frozen {
        raise FrozenAccountError(account_id=account.id, message=f"Account {account.id} is frozen");
    }
    if account.balance.cents < amount_cents {
        raise InsufficientFundsError(account_id=account.id, message=f"Account {account.id} has insufficient funds");
    }
    account.balance = account.balance.subtract(Money(cents=amount_cents));
    account.transactions.append(Transaction(kind=TransactionKind.WITHDRAWAL, amount_cents=amount_cents, note=note));
}

def transfer(src: Account, dst: Account, amount_cents: int, note: str = "") {
    if src.frozen {
        raise FrozenAccountError(account_id=src.id, message=f"Account {src.id} is frozen");
    }
    if dst.frozen {
        raise FrozenAccountError(account_id=dst.id, message=f"Account {dst.id} is frozen");
    }
    if src.balance.cents < amount_cents {
        raise InsufficientFundsError(account_id=src.id, message=f"Account {src.id} has insufficient funds");
    }
    src.balance = src.balance.subtract(Money(cents=amount_cents));
    dst.balance = dst.balance.add(Money(cents=amount_cents));
    src.transactions.append(Transaction(kind=TransactionKind.TRANSFER_OUT, amount_cents=amount_cents, note=note));
    dst.transactions.append(Transaction(kind=TransactionKind.TRANSFER_IN, amount_cents=amount_cents, note=note));
}
