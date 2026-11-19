import from expenses.store { Expense, AddExpense, ListExpenses, category_totals, delete_expense }
import from "@jac/runtime" { jacIsLoggedIn, jacLogout }
import from .components.Login { Login }
import from .components.Expenses { Expenses }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    if not loggedIn {
        return <Login onDone={lambda { loggedIn = True; }}/>;
    }
    <div>
        <button onClick={lambda { jacLogout(); loggedIn = False; }}>Log out</button>
        <Expenses/>
    </div>
}
