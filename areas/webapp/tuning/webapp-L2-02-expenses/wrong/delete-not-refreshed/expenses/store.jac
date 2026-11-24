node Expense {
    has amount: int,
        category: str,
        note: str = "";
}

walker:protect AddExpense {
    has amount: int,
        category: str,
        note: str = "",
        reports: list[Expense] = [];

    can add with Root entry {
        cat = self.category.strip().lower();
        if self.amount <= 0 or not cat { return; }
        report here ++> Expense(amount=self.amount, category=cat, note=self.note.strip());
    }
}

walker:protect ListExpenses {
    has reports: list[Expense] = [];

    can start with Root entry { visit [-->]; }
    can each with Expense entry { report here; }
}

def:protect category_totals -> dict[str, int] {
    totals: dict[str, int] = {};
    for e in [root -->][?:Expense] {
        totals[e.category] = totals.get(e.category, 0) + e.amount;
    }
    return totals;
}

def:protect delete_expense(expense_id: str) -> bool {
    for e in [root -->][?:Expense] {
        if jid(e) == expense_id {
            del e;
            return True;
        }
    }
    return False;
}
