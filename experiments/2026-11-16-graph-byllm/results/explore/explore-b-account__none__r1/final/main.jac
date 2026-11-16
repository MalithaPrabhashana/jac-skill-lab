"""Bank-account advisor demo: a plain Jac object with an LLM-powered method.

Offline-safe: uses byLLM's MockLLM with canned outputs so no real model or
API key is needed. Swapping MockLLM for a real `Model(model_name=...)` is
the only change required to use a real provider.
"""
import from jaclang.byllm.lib { MockLLM }

# To use a real provider instead, swap this one line for e.g.:
#   import from jaclang.byllm.lib { Model }
#   glob llm = Model(model_name="gpt-4o");
# Everything below -- the `by llm(...)` method, its tools and context --
# works unchanged either way.
glob llm = MockLLM(outputs=[
    "Your balance is $150.00, built from 2 recent transactions.",
    "Deposited $50.00. Your new balance is $200.00.",
    "I can't withdraw $500.00 since the balance is only $200.00 -- that would go below zero, so I left the balance unchanged at $200.00.",
]);

obj Account {
    has owner: str;
    has balance: float = 0.0;
    has transactions: list[float] = [];

    def deposit(amount: float) {
        self.balance += amount;
        self.transactions.append(amount);
    }

    def withdraw(amount: float) -> bool {
        if (amount > self.balance) {
            return False;
        }
        self.balance -= amount;
        self.transactions.append(-amount);
        return True;
    }

    '''Answer a question about this bank account, using the account's own
    owner, balance and recent transactions as context. May call deposit
    and withdraw on the account to carry out requested actions.'''
    def advise(question: str) -> str by llm(method="ReAct", tools=[self.deposit, self.withdraw]);
}

with entry {
    acc = Account(owner="Alice", balance=150.0, transactions=[100.0, 50.0]);

    print("=== Account ===");
    print("Owner:", acc.owner);
    print("Balance:", acc.balance);
    print("Transactions:", acc.transactions);

    print("\n=== Normal methods ===");
    acc.deposit(25.0);
    print("After deposit(25.0): balance =", acc.balance, "transactions =", acc.transactions);

    ok = acc.withdraw(500.0);
    print("withdraw(500.0) allowed?", ok, "-- balance stays at", acc.balance);

    print("\n=== LLM-powered advisor method ===");
    print("Q: What is my current balance?");
    print("A:", acc.advise("What is my current balance?"));

    print("\nQ: Please deposit $50.");
    print("A:", acc.advise("Please deposit $50."));
    print("   (balance is now", acc.balance, ")");

    print("\nQ: Please withdraw $500.");
    print("A:", acc.advise("Please withdraw $500."));
    print("   (balance is still", acc.balance, ")");
}
