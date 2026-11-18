"""The Account object: balance, frozen flag, and transaction history."""

import from core.money { Money }
import from accounts.transactions { Transaction }

obj Account {
    has id: str;
    has owner: str;
    has balance: Money = Money(cents=0);
    has frozen: bool = False;
    has transactions: list[Transaction] = [];
}
