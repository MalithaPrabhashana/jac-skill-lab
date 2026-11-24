import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from expenses.store { Expense, AddExpense, ListExpenses, category_totals, delete_expense }

def all_expenses() -> list[Expense] {
    return (root spawn ListExpenses()).reports;
}

test "add reports the new expense" {
    r = root spawn AddExpense(amount=5, category="Food", note="lunch");
    assert len(r.reports) == 1;
    e = r.reports[0];
    assert e.amount == 5;
    assert e.category == "food";
    assert e.note == "lunch";
}

test "category is trimmed and lowercased" {
    root spawn AddExpense(amount=3, category="  Travel ");
    assert [e.category for e in all_expenses()] == ["travel"];
}

test "zero, negative and blank category add nothing" {
    assert len((root spawn AddExpense(amount=0, category="food")).reports) == 0;
    assert len((root spawn AddExpense(amount=-4, category="food")).reports) == 0;
    assert len((root spawn AddExpense(amount=4, category="   ")).reports) == 0;
    assert len(all_expenses()) == 0;
}

test "list reports every expense" {
    root spawn AddExpense(amount=1, category="a");
    root spawn AddExpense(amount=2, category="b");
    root spawn AddExpense(amount=3, category="a");
    assert sorted([e.amount for e in all_expenses()]) == [1, 2, 3];
}

test "totals per category" {
    root spawn AddExpense(amount=10, category="Food");
    root spawn AddExpense(amount=5, category="food");
    root spawn AddExpense(amount=7, category="rent");
    assert category_totals() == {"food": 15, "rent": 7};
}

test "totals are empty with no expenses" {
    assert category_totals() == {};
}

test "delete by id removes only that expense" {
    a = (root spawn AddExpense(amount=10, category="food")).reports[0];
    root spawn AddExpense(amount=4, category="food");
    assert delete_expense(jid(a)) == True;
    assert [e.amount for e in all_expenses()] == [4];
    assert category_totals() == {"food": 4};
}

test "delete of an unknown id is false" {
    root spawn AddExpense(amount=4, category="food");
    assert delete_expense("no-such-id") == False;
    assert len(all_expenses()) == 1;
}

test "each user sees only their own expenses" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "Tr4ck-my-money-9");
        r = client.post("/walker/AddExpense", json={"amount": 9, "category": "food"});
        assert r.ok;
        assert len(client.post("/walker/ListExpenses", json={}).json()["data"]["reports"]) == 1;
        client.register_user("bob", "B0b-keeps-books-7");
        assert len(client.post("/walker/ListExpenses", json={}).json()["data"]["reports"]) == 0;
        assert client.post("/function/category_totals", json={}).json()["data"]["result"] == {};
    } finally {
        client.close();
    }
}

test "endpoints need a login" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        r = client.post("/walker/ListExpenses", json={});
        assert r.status_code == 401;
    } finally {
        client.close();
    }
}
