import from core.errors { UnknownAccountError }
import from accounts.account { Account }

glob accounts_by_id: dict[str, Account] = {};

def add_account(account: Account) {
    accounts_by_id[account.id] = account;
}

def get_account(account_id: str) -> Account {
    if account_id not in accounts_by_id {
        raise UnknownAccountError(account_id=account_id, message=f"No such account: {account_id}");
    }
    return accounts_by_id[account_id];
}

def list_accounts -> list[Account] {
    return list(accounts_by_id.values());
}
