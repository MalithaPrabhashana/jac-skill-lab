"""Bank account advisor demo using byLLM (MockLLM for offline demo)."""
import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[
    "Your current balance is $120.00, built up from deposits and withdrawals of +50.0 and -30.0.",
    MockToolCall(tool="withdraw", args={"amount": 20.0}),
    "Done - I withdrew $20.00 for you. Your new balance is $100.00."
]);

obj Account {
    has owner: str;
    has balance: float = 0.0;
    has transactions: list[float] = [];

    def deposit(amount: float) -> str {
        self.balance += amount;
        self.transactions.append(amount);
        return f"Deposited {amount:.2f}. New balance: {self.balance:.2f}.";
    }

    def withdraw(amount: float) -> str {
        if amount > self.balance {
            return f"Withdrawal of {amount:.2f} refused: would drop balance below zero (current balance {self.balance:.2f}).";
        }
        self.balance -= amount;
        self.transactions.append(-amount);
        return f"Withdrew {amount:.2f}. New balance: {self.balance:.2f}.";
    }

    def advise(question: str) -> str by llm(tools=[self.deposit, self.withdraw]);
}

sem Account.owner = "The name of the account holder.";
sem Account.balance = "The current balance of the account, in dollars.";
sem Account.transactions = "Recent transaction amounts; positive values are deposits, negative values are withdrawals.";
sem Account.advise = "Answer the account owner's question or request about their bank account, using the account's owner, balance and recent transactions as context. If the request asks to move money, call the deposit or withdraw tool instead of just describing what should happen.";
sem Account.advise.question = "The question or instruction from the account owner.";
sem Account.deposit = "Deposit a positive amount of money into the account, increasing the balance.";
sem Account.deposit.amount = "The amount of money to deposit.";
sem Account.withdraw = "Withdraw an amount of money from the account. Refuses and leaves the balance unchanged if the amount is more than the current balance, since the balance may never go negative.";
sem Account.withdraw.amount = "The amount of money to withdraw.";

with entry:__main__ {
    acc = Account(owner="Alice", balance=100.0);

    print("=== Normal methods ===");
    print(acc.deposit(50.0));
    print(acc.withdraw(30.0));
    print(acc.withdraw(1000.0));
    print(f"Balance: {acc.balance:.2f}  Transactions: {acc.transactions}");

    print("\n=== LLM advisor (MockLLM, offline) ===");
    print(acc.advise("What is my current balance?"));
    print(acc.advise("Please withdraw 20 from my account."));
    print(f"Balance after advisor-driven withdrawal: {acc.balance:.2f}  Transactions: {acc.transactions}");
}
