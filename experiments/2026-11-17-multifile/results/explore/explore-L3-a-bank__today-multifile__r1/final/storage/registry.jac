"""In-memory account store shared by the whole program."""

import from accounts.account { Account }
import from core.errors { UnknownAccountError }

glob accounts: dict[str, Account] = {};

def add_account(account: Account) {
    accounts[account.id] = account;
}

def get_account(id: str) -> Account {
    if id not in accounts {
        raise UnknownAccountError(message=f"no account with id '{id}'");
    }
    return accounts[id];
}

def list_accounts -> list[Account] {
    return list(accounts.values());
}
