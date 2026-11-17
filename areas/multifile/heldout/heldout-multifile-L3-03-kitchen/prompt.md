Build a restaurant kitchen order system in Jac, split over several packages that share one copy of the program's state.

Contract (exact paths and names, because hidden tests import them with these project-root paths):

`core/models.jac` (shared types; tests use `import from core.models { Station, Status, Dish, Order }`):
- `enum Station` with members `GRILL`, `FRY`, `COLD`, declared in that order.
- `enum Status` with members `OPEN`, `READY`, `PAID`.
- `obj Dish` with fields `name: str`, `price: int` (in cents) and `station: Station`.
- `obj Order` with fields `id: int`, `table: int`, `dishes: list[str]` (dish names, starts empty) and
  `status: Status` (starts `OPEN`).

`core/store.jac` (the only place state lives; tests use `import from core.store { reset, menu, orders }`):
- `glob menu: dict[str, Dish]` keyed by dish name, and `glob orders: dict[int, Order]` keyed by order id.
  Every other module must read and change these same two dicts; no module keeps its own copy.
- `def reset() -> None`: empty the menu and all orders, and make the next order id 1 again. The tests
  import `menu` and `orders` once at the top and call `reset()` before each test, so `reset()` must empty
  the existing dicts, not replace them with new ones.

`menu/catalog.jac`, re-exported by the barrel `menu/__init__.jac` (tests use
`import from menu { add_dish, get_dish, dishes_for }`):
- `def add_dish(name: str, price: int, station: Station) -> Dish`: add a dish to the menu and return it.
  Raise `ValueError`, and change nothing, if the name is empty, the price is 0 or less, or a dish with
  that name is already on the menu.
- `def get_dish(name: str) -> Dish | None`: the dish, or `None` if it is not on the menu.
- `def dishes_for(station: Station) -> list[str]`: names of the menu dishes made at that station, sorted.

`orders/service.jac`, re-exported by the barrel `orders/__init__.jac` (tests use
`import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }`).
Every function that takes an `order_id` raises `ValueError` if there is no such order.
- `def open_order(table: int) -> int`: create an `OPEN` order for the table and return its id. Ids are
  1, 2, 3, ... in creation order, starting again at 1 after `reset()`. Raise `ValueError` if `table` is
  below 1.
- `def add_to_order(order_id: int, dish_name: str) -> None`: add one portion of a menu dish. The same
  dish may be added more than once. Raise `ValueError` if the dish is not on the menu or the order is not
  `OPEN`.
- `def mark_ready(order_id: int) -> None`: `OPEN` to `READY`. Raise `ValueError` if the order is not
  `OPEN` or has no dishes.
- `def order_total(order_id: int) -> int`: the sum of the prices of every portion in the order.
- `def pay(order_id: int) -> int`: `READY` to `PAID`, returning the order total. Raise `ValueError` if the
  order is not `READY`.
- `def order_status(order_id: int) -> Status`.

`orders/kitchen/board.jac` (a nested package; tests use
`import from orders.kitchen.board { station_load, busiest_station }`):
- `def station_load(station: Station) -> dict[str, int]`: over all `OPEN` orders only, how many portions
  of each dish of that station are still to cook. Dishes with no portions are left out; `{}` if none.
- `def busiest_station() -> Station | None`: the station with the most portions in `OPEN` orders.
  A tie goes to the station declared first in `Station`. `None` if no `OPEN` order has any portion.

`reports/sales.jac` (tests use `import from reports.sales { revenue, best_seller, table_bill }`):
- `def revenue() -> int`: the total of all `PAID` orders.
- `def best_seller() -> str | None`: the dish with the most portions across `PAID` orders only; a tie
  goes to the alphabetically first name. `None` if no order is paid.
- `def table_bill(table: int) -> int`: the total of that table's orders that are not `PAID` yet (both
  `OPEN` and `READY`); 0 if there are none.

`tests/fixtures.jac` (tests use `import from tests.fixtures { seed_menu }`):
- `def seed_menu() -> None`: add exactly these dishes through `add_dish`: `burger` 900 `GRILL`,
  `steak` 2500 `GRILL`, `fries` 400 `FRY`, `salad` 700 `COLD`, `soda` 300 `COLD`.

`main.jac` at the project root: a demo under `with entry:__main__ { ... }` that calls `reset()`,
`seed_menu()`, opens and pays an order, and prints the revenue. No file may run code when it is
imported (no top-level statements outside `with entry:__main__`, and no `with entry` blocks in the
package files).

`jac check .` must report no errors and `jac run main.jac` must run.
