enum TransactionKind {
    DEPOSIT,
    WITHDRAWAL,
    TRANSFER_IN,
    TRANSFER_OUT
}

obj Transaction {
    has kind: TransactionKind;
    has amount_cents: int;
    has note: str = "";
}
