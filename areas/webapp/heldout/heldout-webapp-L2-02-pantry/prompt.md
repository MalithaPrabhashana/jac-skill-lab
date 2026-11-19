Build a pantry web app in Jac: keep a list of food items with quantities, use them up, and see which ones are running low.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed.

Contract (hidden tests write `import from pantry { Item, AddItem, ListItems, UseItem }` and spawn the
walkers on `root`, reading what they `report`):

- `pantry.jac` at the project root holds the server API:
  - `node Item` with fields `name: str` and `qty: int`. Items are nodes attached to `root`, so they
    persist.
  - `walker:pub AddItem` with fields `name: str` and `qty: int`. The name is trimmed and lowercased.
    If the name is then empty, or `qty` is below 1, it changes nothing and reports nothing. If an
    `Item` with that name is already attached to `root`, it adds `qty` to that item; otherwise it
    attaches a new `Item`. Either way it reports the item, once. There is only ever one `Item` per
    name.
  - `walker:pub ListItems`: reports every `Item` attached to `root`, one report per item, sorted by
    name a to z.
  - `walker:pub UseItem` with fields `item_id: str` (the item's `jid`) and `qty: int = 1`. It takes
    `qty` away from that item and reports the quantity left, once. If that leaves 0 or less, it
    deletes the item and reports `0`. If no item attached to `root` has that id, or `qty` is below 1,
    it changes nothing and reports `-1`.
- `main.jac` imports the walkers and exports the client `def:pub app`. The client uses file-based
  routing in `pages/`, with a layout shown on every page that has two links: `All items` (to `/`)
  and `Running low` (to `/low`).
- `/` (the main page):
  - a form with a text input with placeholder `Item name`, a number input with placeholder
    `Quantity`, and a submit button labelled `Add`. Submitting it with a blank name shows the text
    `Name is required`; with a quantity below 1 it shows `Quantity must be at least 1`. In both cases
    nothing is added. A valid submit spawns `AddItem`, then refreshes the list without a page reload.
  - one line per item, showing `<name> x<qty>` (for example `rice x3`), in the order `ListItems`
    reports them. Each line has its own button labelled `Use one` that spawns `UseItem` with 1 for
    that item and then refreshes the list.
- `/low`: shows, in the same `<name> x<qty>` form, only the items whose quantity is 2 or less. When
  there are none, it shows the text `Nothing is running low`.

Use at most five `.jac` files. No top-level code may run when another file imports any of them.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
