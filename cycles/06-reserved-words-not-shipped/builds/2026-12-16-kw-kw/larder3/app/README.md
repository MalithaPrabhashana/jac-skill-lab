# Larder

A recipe and meal-planning web app, built with neojac 0.6.11. Each cook keeps their ingredients and recipes in it.
A recipe can use other recipes (a sauce, a dough), at any depth. Larder works out a dish's cost and allergens through
every level, builds a shopping list for the week, and uses AI to import pasted recipes and to suggest substitutes.

## Run it

```sh
scripts/serve.sh            # builds what changed and serves on http://127.0.0.1:10040/
```

`scripts/serve.sh` reads only `OPENAI_API_KEY` from `~/Work/testing-apps/.env`
(set `LARDER_ENV` to use another file, or export `OPENAI_API_KEY` yourself), and runs `.bin/neojac` (0.6.11,
git-ignored). `JAC_LARDER_LISTEN` changes the address. Data is kept in `.jac/data/larder/`;
`scripts/serve.sh --fresh` starts empty (the old data is moved aside).

First time on a new checkout: `.bin/neojac install` (the page's npm packages).

## Layout

| Module | Space | What it holds |
|---|---|---|
| `model.jac` | shared | Allergens, units, days, and every type a page is sent |
| `pantry.jac` | server | The graph: `Ingredient`, `Recipe`, `Day` nodes; `UsesIngredient`, `UsesRecipe`, `Planned` edges; cost, allergen, loop and shopping roll-ups; the `UsersOf` walker for "used in" |
| `svc.jac` | server | `:prot` endpoints for the larder, recipes, week plan and shopping list |
| `chef.jac` | server | The AI: `read_recipe` and `suggest_swaps` answered `by llm()` (OpenAI, `gpt-5.4-mini`, set in `jac.toml`) |
| `web.jac`, `pages/*` | browser | Entry and theme, layout, sign-in, larder, recipes, recipe, import, plan, shopping |

Every endpoint is `:prot` and works on the signed-in caller's own `root`, and an id is looked up only among
that caller's nodes, so a cook never sees another's data.

## Check and test

```sh
.bin/neojac check larder
.bin/neojac test            # pantry.jac and chef.jac tests
.bin/neojac fmt --check .
```
