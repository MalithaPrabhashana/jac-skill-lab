---
name: jac-multifile
description: Load before writing a Jac program that spans several files or folders - packages, imports between .jac files, __init__.jac barrels, .impl.jac annexes, shared module state (glob), nodes/edges/walkers declared in different files, and tests in a tests/ folder.
---

# Jac across files and folders

Check with `jac check .` (every `.jac` under the folder; `jac check main.jac` skips errors inside imported files). Run with `jac run main.jac`, test with `jac test tests/test_x.jac`, all from the project root.

## Layout

- A folder of `.jac` files is a package; no `__init__.jac` needed. `models/book.jac` is `models.book`.
- Demo code in `main.jac` goes in `with entry:__main__ { ... }`; other modules hold declarations only.
- Keep experiments out of the project: `jac check .` checks them too, and a second copy of a package (`scratch/models/book.jac`) gives E1053 "Cannot assign Book to parameter 'book' of type Book". Try behaviour in a test in `tests/` (it stays part of the project) rather than a scratch file you then have to delete.

## Imports

- Write `import from models.book { Book, make_book }` with no `;` after the `}` (`};` is E0030), not `from models.book import Book` (E0005).
- Write `import models.book;` then `models.book.Book(...)` for qualified use.
- No-dot paths start at the project root from every folder, `tests/` included: write `import from shapes.shape { Circle }`, not `import from shape { Circle }` (W1100 Module not found) and not `import from ..shapes.shape { Circle }` (check passes, `jac test` fails "attempted relative import beyond top-level package").
- Inside a package import a sibling as `.item` or `shop.item`, never bare `item`: check and run accept it, but `jac test` of any file importing the package prints `1 skipped` and runs nothing.

## Barrels

`shop/__init__.jac` re-exports, so callers write `import from shop { Item, add }` and get the same objects:

```jac
import from .item { Item }
import from .stock { add, reset }
```

## Module state

- Write `glob counts: dict[str, int] = {};` at module level, not `counts = {};` (E0005, E0030).
- Functions assign globs directly; there is no `global` statement (E0002):

```jac
glob added: int = 0;
def reset { counts.clear(); added = 0; }
```

- Every importer shares one copy of a module's globs.
- Text over several lines needs `"""..."""`; a newline inside `"..."` is E0100.

## Types across files

- An edge in its own file imports its node types and names its endpoints; `edge Track { ... }` is E2086:

```jac
import from graph.stations { Station }

edge Track: Station --> Station { has minutes: int; }
```

- Edge objects between two nodes: `[edge a ->:Track:-> b]`, then read fields (`es[0].minutes`); edges have no `.target`.
- Methods have no `self` parameter (E0052, E2015): `def add(b: Book) { self.books.append(b); }`.

## Declarations and bodies in two files

`shop/item.jac` declares; `shop/item.impl.jac` (same folder, same base name, no import between them) holds the bodies. A declared method with no body anywhere is E2087.

```jac
obj Item { has name: str; has price: float; def total(qty: int) -> float; }
```

```jac
impl Item.total(qty: int) -> float { return self.price * qty; }
```

## Tests in tests/

The test name is a string; `test item_total {` is E0001.

```jac
import from shop.item { Item }

test "item total" { assert Item(name="pen", price=2.0).total(3) == 6.0; }
```

## Other

- Lambdas are braced: `sorted(ws, key=lambda (w: str) { (-counts[w], w); })`; `lambda w: ...` is E0022.
- `jac run` may print `note: ... preferred native but did not lower ... (error[E5092] ...)`. A note: the program ran.
