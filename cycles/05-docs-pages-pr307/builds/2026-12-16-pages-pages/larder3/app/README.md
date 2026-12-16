# Larder

Recipes, costs, allergens and a week plan for home cooks, built with neojac 0.6.11.

## Run it

```sh
neojac install                                   # once: the page's npm packages
export OPENAI_API_KEY=...                        # the app's AI features use OpenAI
JAC_LARDER_LISTEN=127.0.0.1:9961 neojac run larder
```

Open http://127.0.0.1:9961/, sign up, and start with **Ingredients**.
`neojac build larder` writes one program, `dist/larder-<platform>`, with the pages inside it.
Data is kept in `.jac/data/larder/` (or where `JAC_LARDER_DATA` says).

## How it is laid out

| Module | Holds |
|---|---|
| `model.jac` | The records that cross between the server and the pages |
| `kept.jac` | The graph: `Ingredient`, `Recipe`, `PlanEntry` nodes and the `UsesIngredient`, `UsesRecipe`, `Cooks` edges |
| `larder.jac` | Ingredient endpoints |
| `recipes.jac` | Recipe endpoints: cost and allergens at any depth, loop refusal, "used in" |
| `ai.jac` | `parse_recipe` / `save_draft` and `suggest_substitutes`, answered `by llm()` |
| `week.jac` | The week plan and the shopping list |
| `pages/`, `ui/`, `web.jac`, `styles/` | The React pages |

Every endpoint is `:prot` and reads only the caller's own `root`, so each user sees only their own data.

## Checks

```sh
neojac check --space api && neojac check --space site
neojac test
neojac fmt --check .
```
