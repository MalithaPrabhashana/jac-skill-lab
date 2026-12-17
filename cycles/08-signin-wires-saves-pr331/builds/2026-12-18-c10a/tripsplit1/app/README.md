# Tripsplit

Friends on a trip log what each of them paid, and Tripsplit works out who owes whom.
Built with neojac 0.6.15.

## Run it

```sh
neojac run tripsplit                                   # http://127.0.0.1:8000/
JAC_TRIPSPLIT_LISTEN=127.0.0.1:9000 neojac run tripsplit
neojac build tripsplit                                 # one program: dist/tripsplit-<platform>
```

Data is kept in `.jac/data/tripsplit/` (`graph.db`, `accounts.db`), or where
`JAC_TRIPSPLIT_DATA` says, and survives restarts.

## Test it

```sh
neojac test
```

- `test/money.test.jac`: amounts to the cent, equal and exact shares, and settling up in the
  fewest payments (checked against an exhaustive search).
- `test/ledger.test.jac`: trips, invite codes, expenses, payments, balances adding up to zero,
  the daily reminder, and that a person cannot see or change a trip they are not a member of.

## How it is laid out

| Module | Holds |
|---|---|
| `ident.jac` | An email and the account name the sign-in keeps for it (`ana@x.com` is `ana~x.com`) |
| `money.jac` | Parsing and writing cents, splitting, checking exact shares, settling up |
| `model.jac` | The values the server sends a page |
| `ledger.jac` | The graph (people, trips, expenses, payments, reminders) and its rules |
| `api.jac` | The server's endpoints, each for a signed-in person, and the daily reminder |
| `web.jac`, `pages/`, `ui/` | The browser side (the `dom` UI plugin) |

## Rules worth knowing

- An equal split gives the odd cents to the members who joined first: 10.00 among three is
  3.34, 3.33, 3.33.
- A payment counts as paid by who sent it and owed by who got it.
- A member can leave only with a zero balance. An expense or payment involving someone who has
  left can no longer change, since that would move the balance they left at.
- The reminder runs once a day for anyone owing more than 20.00 in a trip. Each person keeps one
  reminder per trip, which a later day's replaces until they dismiss it.
