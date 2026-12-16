obj InsufficientFunds(Exception) {}

def withdraw(balance: int, amount: int) -> int {
    if amount > balance {
        raise InsufficientFunds(f"need {amount - balance} more");
    }
    return balance - amount;
}

with entry {
    try {
        withdraw(10, 25);
    } except (InsufficientFunds, ValueError) as e {
        print("refused:", e);
    } finally {
        print("done");
    }
    assert withdraw(10, 3) == 7, "arithmetic";
}
