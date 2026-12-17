# Tripsplit

Friends on a trip log what each of them paid; Tripsplit works out who owes whom.
Built with neojac 0.6.15.

## Run

```sh
neojac run tripsplit                                   # http://127.0.0.1:8000/
JAC_TRIPSPLIT_LISTEN=127.0.0.1:9901 neojac run tripsplit
neojac test                                            # money rules, access rules, reminders
```

Data (accounts and the graph) is kept in `.jac/data/tripsplit/` and survives restarts.
Set `JAC_TRIPSPLIT_DATA` to keep it elsewhere.

## Layout

| File | Holds |
|---|---|
| `money.jac` | Cents: parsing, showing, equal splits, the fewest payments that settle balances |
| `views.jac` | What the server sends the pages |
| `ledger.jac` | The server: people, trips, members, expenses, payments, reminders |
| `pages/` | Sign-in, home (`/`), trip (`/trip/:id`), and the layout around them |
| `ui/expense_form.jac` | The add/edit expense form |
| `money.test.jac`, `ledger.test.jac` | The tests |
