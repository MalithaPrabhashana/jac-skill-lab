obj Account {
    has owner: str,
        balance: float = 0.0,
        history: list[float] = [];

    def deposit(amount: float) -> Account {
        self.balance += amount;
        self.history.append(amount);
        return self;
    }

    static def opening(owner: str) -> Account {
        return Account(owner=owner, balance=10.0);
    }
}

obj Savings(Account) {
    has rate: float = 0.02,
        yearly: float postinit;

    def postinit {
        self.yearly = self.balance * self.rate;
    }
}

with entry {
    a = Account("ann").deposit(5.0).deposit(2.5);
    print(a);
    print(Account.opening("bo").balance, a == Account("ann", 7.5, [5.0, 2.5]));
    s = Savings(owner="cy", balance=100.0);
    print(s.yearly, isinstance(s, Account));
}
