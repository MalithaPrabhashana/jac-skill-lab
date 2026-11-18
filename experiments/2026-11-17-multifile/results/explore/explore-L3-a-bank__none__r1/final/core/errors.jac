obj InsufficientFundsError(Exception) {
    has account_id: str = "";
    has message: str = "Insufficient funds";
}

obj UnknownAccountError(Exception) {
    has account_id: str = "";
    has message: str = "Unknown account";
}

obj FrozenAccountError(Exception) {
    has account_id: str = "";
    has message: str = "Account is frozen";
}
