# Tripsplit

Friends on a trip log what each of them paid, and Tripsplit works out who owes whom.
A neojac 0.6.15 app: one native server space (`api`) and one browser space (`site`, on the
`dom` UI plugin, so it needs no npm packages), served together by the app `tripsplit`.

## Run it

```sh
neojac run tripsplit                                   # http://127.0.0.1:8000/
JAC_TRIPSPLIT_LISTEN=127.0.0.1:9920 neojac run tripsplit
neojac test                                            # every test: money, trips, ledger, reminders
```

Data is kept in `.jac/data/tripsplit/` (or wherever `JAC_TRIPSPLIT_DATA` says), and survives a
restart. `neojac build tripsplit` writes one self-contained program to `dist/`.

## Where things are

| Module | What it holds |
|---|---|
| `money.jac` | Cents: reading and showing amounts, the equal split, the fewest payments that settle up. Compiled into both the server and the pages |
| `views.jac` | The records the server and the pages pass each other |
| `people.jac` | A `Person` per account (display name, email), under the account's own root |
| `trips.jac` | `Trip` nodes under `root.shared`, `Member` edges, invite codes, and `trip_for`, the guard every trip action passes through |
| `ledger.jac` | Expenses (`Spent`, `PaidBy`, `Share` edges), payments, balances, settle-up, leaving at zero |
| `home.jac` | The home page's calls: your trips with your balance in each, creating and joining |
| `reminders.jac` | The daily reminder (`@schedule`, checked hourly, run once a day), dismissing it |
| `pages/`, `ui/`, `web.jac`, `styles/` | The pages: sign in, sign up, home, trip |

## A neojac 0.6.15 defect to know about

Now and then an incremental build stops with

```text
RuntimeError: what is known of people.__jac_endpoint_save_profile is read where it is not held
```

even though nothing in the source is wrong: the same tree builds from an empty store. It comes from
units neojac reuses from its store (`neojac docs toolchain/store`). Build once with an empty store:

```sh
NEOJAC_STORE_DIR="$(mktemp -d)" neojac run tripsplit
```
