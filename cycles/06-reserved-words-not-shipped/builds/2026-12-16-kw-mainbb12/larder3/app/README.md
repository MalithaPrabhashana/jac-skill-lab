# Larder

Recipes and meal planning for home cooks, built with neojac 0.6.11.

- **Larder**: ingredients with a unit (g, ml, piece), a price per unit and their allergens.
- **Recipes**: a recipe uses ingredients and other recipes (a sauce, a dough), at any depth.
  Cost per serving and allergens are worked out through every level, each allergen with the
  used recipe that brings it in. A use that would make a recipe contain itself is refused,
  naming the loop. "Used in" lists every recipe above it.
- **AI**: paste a recipe as text and review the draft before saving; ask for substitutes for
  an allergen on any recipe page.
- **Week plan**: recipes on days with servings, and a shopping list with used recipes
  expanded, quantities added up per ingredient, and the week's total cost.

Each account sees only its own larder, recipes and plan. Everything is kept by the server in
`.jac/data/larder/`, so a reload or a restart loses nothing.

## Run it

The project pins neojac 0.6.11 at `.tools/neojac` (ignored by git; download the
`neojac-0.6.11-<platform>.gz` asset of release v0.6.11 there if it is missing).

```sh
.tools/neojac install                       # once: the page's npm packages
export OPENAI_API_KEY=...                   # the AI features use OpenAI (gpt-4.1-mini)
JAC_LARDER_LISTEN=127.0.0.1:8000 .tools/neojac run larder
```

Open http://127.0.0.1:8000/ and create an account. Without a valid key the AI actions show
an error with a retry button, and everything else works.

## Layout

| Module | Space | Holds |
|---|---|---|
| `model.jac` | both | The values the server and pages exchange; units, allergens, days |
| `kitchen.jac` | server | Nodes and edges, and cost, allergen, loop, used-in and shopping sums |
| `api.jac` | server | The signed-in cook's endpoints (`:prot`) |
| `chef.jac` | server | The two `by llm()` functions and their `sem`s |
| `web.jac`, `pages/`, `ui/` | browser | The React pages and shared components |

```sh
.tools/neojac check larder && .tools/neojac check --space site
.tools/neojac test
```
