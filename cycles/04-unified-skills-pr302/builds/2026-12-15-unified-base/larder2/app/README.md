# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.
Home cooks keep ingredients and recipes in Larder. Recipes can use other recipes (a sauce, a dough)
to any depth. Larder works out cost per serving and allergens at every depth, refuses loops,
builds the week's shopping list, and uses AI to import pasted recipes and suggest allergen substitutes.

## Run it

```sh
.tools/neojac install                     # once: the pages' npm packages
OPENAI_API_KEY=... JAC_LARDER_LISTEN=127.0.0.1:9440 .tools/neojac run larder
```

Then open http://127.0.0.1:9440/, sign up, and start with the larder.

- `.tools/neojac` is the neojac 0.6.11 binary for macOS (aarch64), from release `v0.6.11`. It is not committed.
- The AI features use OpenAI through neojac's `openai` llm plugin (`[llm]` in `jac.toml`), model `gpt-5.4-mini`.
  The key is read from `OPENAI_API_KEY` in the server's environment and is never stored in the project.
  `JAC_LLM_MODEL` overrides the model where the server runs.
- Data is kept in `.jac/data/larder/` (`graph.db`, `accounts.db`); `JAC_LARDER_DATA` puts it elsewhere.
  `neojac run larder --fresh` sets the old data aside and starts empty.

## Layout

| Module | What it owns |
|---|---|
| `model.jac` | The shapes the pages and the server exchange, the units, allergens and days |
| `larder.jac` | Node and edge types (`Ingredient`, `Recipe`, `PlanItem`, `UsesIngredient`, `UsesRecipe`, `Plans`) and the ingredient endpoints |
| `recipes.jac` | Recipe endpoints; cost, allergens, loop detection and "used in" at any depth; recipe expansion |
| `chef.jac` | The AI: `read_recipe` and `suggest_swaps` are `by llm()` functions; drafts and substitutes endpoints |
| `planner.jac` | The week plan and its shopping list |
| `web.jac`, `pages/`, `ui/` | The React pages and shared components; `styles/site.css` holds light and dark themes |

Bodies live in each module's `impl/` annex. `archwire.jac` declares the spaces (`api`, native; `web`, browser),
the app `larder`, and every import between modules.

## Rules it keeps

- Every data endpoint is `:prot`, works on the caller's own `root`, and looks nodes up only among that
  root's own, so users see only their own larder, recipes and plan.
- Everything is in the app's kept graph, written at the end of each call, so a reload loses nothing.
- An AI failure reaches the page as a short message with a Retry button.

## Checks

```sh
.tools/neojac check larder     # quiet when the app is right
.tools/neojac test             # recipe cost, allergen, loop and expansion tests
.tools/neojac fmt --check .
```
