Build a small event ticketing system in Jac, organised into several packages that depend on each other.

Files and names (hidden tests import them, run from the project root):

- `core/models.jac`: declarations only.
  - `enum Tier` with members `STANDARD` and `VIP`.
  - `obj Event` with fields `code: str`, `name: str`, `capacity: int`, `base_price: int` (cents), and
    a method `def price_for(tier: Tier) -> int` (STANDARD pays `base_price`, VIP pays twice it).
  - `obj Ticket` with fields `id: int`, `event_code: str`, `holder: str`, `tier: Tier`, `price: int`.
- `core/models.impl.jac`: the body of `Event.price_for`. Method bodies of `core/models.jac` live here,
  not in `core/models.jac`.
- `core/errors.jac`: exception classes `UnknownEvent`, `SoldOut` and `UnknownTicket`, each a subclass
  of `Exception`.
- `store/state.jac`: the program's one in-memory store, shared by every module (not a copy per
  importer): the events by code, the live tickets by id, and the next ticket id. Also
  `def reset()`, which empties the store and restarts ticket ids at 1.
- `services/events.jac`:
  - `def add_event(code: str, name: str, capacity: int, base_price: int) -> Event`: stores and returns
    the event (adding a code again replaces the old event).
  - `def get_event(code: str) -> Event`: raises `UnknownEvent` for an unknown code.
  - `def seats_left(code: str) -> int`: capacity minus live tickets for that event; raises `UnknownEvent`.
- `services/booking.jac`:
  - `def book(code: str, holder: str, tier: Tier) -> Ticket`: raises `UnknownEvent` for an unknown code
    and `SoldOut` when no seats are left; otherwise stores and returns a ticket priced with
    `price_for`. Ticket ids start at 1 after a reset and go up by one per booking.
  - `def cancel(ticket_id: int)`: removes the ticket, which frees its seat; raises `UnknownTicket` if
    there is no live ticket with that id.
- `reports/sales.jac`:
  - `def revenue(code: str) -> int`: sum of `price` over the live tickets of that event (0 if none).
  - `def holders(code: str) -> list[str]`: holder names of the live tickets of that event, sorted
    alphabetically (a name appears once per ticket).
- `reports/__init__.jac`: re-exports `revenue` and `holders`, so callers can write
  `import from reports { revenue, holders }`.
- `tests/test_booking.jac`: at least three of your own tests (booking, sold out, cancel), passing with
  `jac test tests/test_booking.jac`.
- `main.jac` at the project root: adds two events, books a few tickets (one VIP), shows one caught
  `SoldOut`, cancels one ticket, and prints revenue and holders. Put the demo under
  `with entry:__main__ { ... }`.

No code may run at import time apart from declarations. `jac check .` must report no errors,
`jac run main.jac` must run, and `jac test tests/test_booking.jac` must pass.
