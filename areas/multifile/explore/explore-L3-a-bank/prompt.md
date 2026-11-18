Build a small banking system in Jac, organised into several packages that depend on each other:
- `core/money.jac`: an `obj Money` in integer cents with add and subtract helpers, and a format function.
- `core/errors.jac`: error types for insufficient funds, unknown account and frozen account.
- `storage/registry.jac`: an in-memory store of accounts shared by the whole program (one store, not a
  copy per importer), with functions to add, get and list accounts.
- `accounts/account.jac`: `obj Account` (id, owner, balance as Money, frozen flag, list of transactions).
- `accounts/transactions.jac`: `obj Transaction` and an enum of transaction kinds.
- `services/transfers.jac`: deposit, withdraw and transfer, raising the core errors where needed and
  recording transactions on both accounts for a transfer.
- `reports/statement.jac`: builds a text statement for one account from its transactions.
- `tests/test_bank.jac`: tests for deposits, withdrawals, a transfer, and each error, run with
  `jac test tests/test_bank.jac`.
- `main.jac`: opens a few accounts, moves money, shows one caught error, and prints a statement.

`jac check .` must report no errors, `jac run main.jac` must run, and `jac test tests/test_bank.jac`
must pass.
