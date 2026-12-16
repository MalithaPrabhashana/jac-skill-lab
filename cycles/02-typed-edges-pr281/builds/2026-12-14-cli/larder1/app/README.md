# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Home cooks keep their ingredients and recipes in Larder. A recipe uses ingredients and other
recipes (a sauce, a dough), to any depth. Larder works out what a dish costs per serving, which
allergens it contains and which used recipe brings each one in, refuses a use that would make a
recipe contain itself, plans the week and builds the shopping list. AI reads a pasted recipe into
a draft you review before saving, and suggests substitutes for an allergen.

## Run it

```sh
./bin/neojac install          # once: the page's npm packages
./scripts/serve.sh            # builds and serves on http://127.0.0.1:9320/
```

`scripts/serve.sh` reads only `OPENAI_API_KEY` from the `.env` five directories above the
project (or the file `LARDER_ENV_FILE` names, or `OPENAI_API_KEY` already in the environment).
`JAC_LARDER_LISTEN` changes the address. Data is kept in `.jac/data/larder/`; `--fresh` starts
empty (the old data is moved aside).

`bin/neojac` is the neojac 0.6.11 macOS binary from the v0.6.11 release (not committed).

## Tests

```sh
./bin/neojac test larder.jac
./bin/neojac check && ./bin/neojac check --space site
```

## How it is laid out

| File | What it holds |
|---|---|
| `archwire.jac` | The spaces (`api` on the server, `site` in the browser), the app, and every wire |
| `model.jac` | The views both sides share (`RecipeDetail`, `ShoppingList`, ...) |
| `larder.jac` | The graph: `Ingredient`, `Recipe`, `Meal` nodes; `UsesIngredient`, `UsesRecipe`, `Cooks` edges; every endpoint for the larder, recipes, plan and shopping list |
| `chef.jac` | The AI: `read_recipe` and `find_swaps` are `by llm()` functions; `parse_recipe`, `save_draft`, `suggest_substitutes` are the endpoints |
| `pages/` | `login`, `recipes`, `recipe/:id`, `ingredients`, `import`, `plan`, `shopping`, and the `layout` |
| `ui/kit.jac` | Spinner, error box with retry, allergen chips and picker, money and quantity formatting |

Bodies live in each module's `impl/` annex, as neojac's lint rules require.

### Notes

- Every endpoint is `:prot` and works on the caller's own `root`, so a user only ever sees their
  own larder, recipes and plan; ids from another account resolve to nothing.
- A use of a recipe is a `UsesRecipe` edge whose quantity is in servings of it. Its cost is
  `quantity × (that recipe's batch cost ÷ its servings)`. The shopping list scales each planned
  meal by `servings planned ÷ recipe servings` and walks down the same edges.
- Before adding a recipe use, the server searches down from the target for the recipe being
  edited; if found, the use is refused and the loop is named (`A → B → C → A`).
- "Used in" is a walker (`FindUsers`) that climbs `UsesRecipe` edges backwards.
- The model is `gpt-5.4-mini` on the `openai` plugin (`jac.toml`, `[llm.openai]`).
  `gpt-5-mini`, the plugin's default, is deprecated for the key this was built with.
  AI failures come back as results with a readable message; the pages show it with a retry button.
