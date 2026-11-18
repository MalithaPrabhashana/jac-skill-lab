"""Core error types raised by banking services."""

obj InsufficientFundsError(Exception) {
    has message: str = "Insufficient funds";
}

obj UnknownAccountError(Exception) {
    has message: str = "Unknown account";
}

obj FrozenAccountError(Exception) {
    has message: str = "Account is frozen";
}
