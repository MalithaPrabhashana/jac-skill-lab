import from accounts.account { Account }
import from accounts.transactions { Transaction, TransactionKind }
import from core.money { Money }

def kind_label(kind: TransactionKind) -> str {
    labels = {
        TransactionKind.DEPOSIT: "DEPOSIT",
        TransactionKind.WITHDRAWAL: "WITHDRAWAL",
        TransactionKind.TRANSFER_IN: "TRANSFER IN",
        TransactionKind.TRANSFER_OUT: "TRANSFER OUT"
    };
    return labels[kind];
}

def build_statement(account: Account) -> str {
    lines = [f"Statement for {account.owner} (account {account.id})"];
    lines.append(f"Status: {'FROZEN' if account.frozen else 'ACTIVE'}");
    lines.append("-" * 40);
    for txn in account.transactions {
        amount = Money(cents=txn.amount_cents).format();
        line = f"{kind_label(txn.kind):<14} {amount:>10}  {txn.note}";
        lines.append(line);
    }
    lines.append("-" * 40);
    lines.append(f"Balance: {account.balance.format()}");
    return "\n".join(lines);
}
