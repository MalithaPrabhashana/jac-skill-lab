"""Builds a text statement for one account from its transaction history."""

import from core.money { format_money }
import from accounts.account { Account }

def build_statement(account: Account) -> str {
    lines: list[str] = [
        f"Statement for {account.owner} ({account.id})",
        f"Balance: {format_money(account.balance)}",
        "-" * 30,
    ];
    for tx in account.transactions {
        line = f"{tx.kind.name:<14} {format_money(tx.amount)}";
        if tx.note {
            line = f"{line}  {tx.note}";
        }
        lines.append(line);
    }
    return "\n".join(lines);
}
