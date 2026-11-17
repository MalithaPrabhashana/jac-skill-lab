"""Transaction records kept on each account."""

import from core.money { Money }

enum TxKind { DEPOSIT, WITHDRAWAL, TRANSFER_IN, TRANSFER_OUT }

obj Transaction {
    has kind: TxKind;
    has amount: Money;
    has note: str = "";
}
