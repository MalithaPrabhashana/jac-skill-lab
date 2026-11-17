---
name: jac-multifile
description: Load before writing a Jac program that spans several files or folders - packages, imports between .jac files, __init__.jac barrels, .impl.jac annexes, shared module state (glob), nodes/edges/walkers declared in different files, and tests in a tests/ folder.
---

# Jac across files and folders

Check with `jac check .` (`jac check main.jac` skips errors inside imported files). Run `jac run main.jac` and `jac test tests/test_shop.jac` from the project root.

## Rules

- A folder of `.jac` files is a package; no `__init__.jac` needed. Only `main.jac` has a demo, in `with entry:__main__ { ... }`.
- Keep experiments out of the project: `jac check .` checks them; a second copy of a package gives E1053 "Cannot assign Book to ... Book".
- `import from pkg.mod { A, b }` (no `;`), not Python `from pkg.mod import A` (E0005). `import pkg.mod;` then `pkg.mod.A`.
- No-dot paths start at the project root from every folder, `tests/` included. Not `import from item {...}` from another folder (W1100), not `..shop.item` (`jac test` fails "attempted relative import beyond top-level package").
- Inside a package import a sibling as `.item` or `shop.item`, never bare `item`: check and run accept it, but `jac test` of a file importing the package prints `1 skipped` and runs nothing.
- Module-level variables need `glob name: T = value;`; bare `name = value;` is E0005/E0030. No `global` statement (E0002): functions assign globs directly. All importers share one copy.
- Text over several lines needs `"""..."""` (E0100).
- An edge declared apart from its nodes imports them and names endpoints; `edge Track { ... }` is E2086.
- Edge objects between two nodes: `[edge a ->:Track:-> b]` (see `main.jac`); edges have no `.target`.
- Methods have no `self` parameter (E0052, E2015).
- Lambdas are braced: `lambda (w: str) { -counts[w]; }`; `lambda w: ...` is E0022.
- `x.jac` + `x.impl.jac` in the same folder pair up with no import; a method with no body anywhere is E2087.
- Test names are strings: `test "name" { ... }`, not `test name {` (E0001).
- A `note: ... (error[E5092] ...)` from `jac run` is only a note; the program ran.

## Example project (runs as is)

```
main.jac
shop/__init__.jac  shop/item.jac  shop/item.impl.jac  shop/stock.jac
graph/stations.jac  graph/lines.jac
tests/test_shop.jac
```

`shop/item.jac`
```jac
obj Item {
    has name: str;
    has price: float;
    def total(qty: int) -> float;
}
```

`shop/item.impl.jac`
```jac
impl Item.total(qty: int) -> float {
    return self.price * qty;
}
```

`shop/stock.jac`
```jac
import from .item { Item }

glob counts: dict[str, int] = {};
glob added: int = 0;
glob NOTE: str = """Stock levels
are kept per item name.""";

def add(i: Item, n: int) {
    counts[i.name] = counts.get(i.name, 0) + n;
    added += n;
}

def reset {
    counts.clear();
    added = 0;
}
```

`shop/__init__.jac`
```jac
import from .item { Item }
import from .stock { add, reset }
```

`graph/stations.jac`
```jac
node Station { has name: str; }
```

`graph/lines.jac`
```jac
import from graph.stations { Station }

edge Track: Station --> Station { has minutes: int; }
```

`main.jac`
```jac
import from shop { Item, add }
import shop.stock;
import from graph.stations { Station }
import from graph.lines { Track }

with entry:__main__ {
    i = Item(name="pen", price=1.5);
    add(i, 3);
    print(i.total(2), shop.stock.added);
    a = Station(name="a");
    b = Station(name="b");
    a +>:Track(minutes=3):+> b;
    print([e.minutes for e in [edge a ->:Track:-> b]]);
}
```

`tests/test_shop.jac`
```jac
import from shop.item { Item }
import from shop.stock { add, reset }
import shop.stock;

test "item total" {
    assert Item(name="pen", price=2.0).total(3) == 6.0;
}

test "stock is shared" {
    reset();
    add(Item(name="pen", price=1.0), 2);
    assert shop.stock.added == 2;
}
```
