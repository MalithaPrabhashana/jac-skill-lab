# Larder

Larder is a recipe and meal-planning web app for home cooks, built with
[neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Larder.** Each ingredient has a unit (g, ml or piece), a price per unit, and the allergens it contains (gluten, dairy, egg, nuts, soy, fish).
- **Recipes.** A recipe uses ingredients and other recipes, to any depth. Its page shows its cost per serving, every allergen it contains with the recipe that brings each one in, and every recipe that uses it, directly or not. A use that would make a recipe contain itself is refused, and the page shows the loop.
- **AI.** Paste a recipe as text and the AI turns it into a draft. The draft is matched against your larder and your recipes, and you review it before it is saved. On a recipe's page, pick an allergen and the AI suggests substitutes, each with a short reason.
- **Week plan and shopping list.** Put recipes on days with a number of servings. The shopping list expands any recipes used inside recipes and adds up each ingredient for the week, with the total cost.

Every user sees only their own larder, recipes and plan. All data is kept on the server, so reloading the page loses nothing.

## Run it

You need the neojac 0.6.11 binary. This checkout keeps it at `bin/neojac`, which git ignores.

```sh
bin/neojac install                      # once: the page's npm packages
OPENAI_API_KEY=... JAC_WEB_LISTEN=127.0.0.1:9541 bin/neojac run web
```

Then open http://127.0.0.1:9541/ and create an account.

- The AI features use OpenAI through neojac's `openai` plugin. The model is set in `jac.toml` under `[llm.openai]`, and `JAC_LLM_MODEL` overrides it.
- Without a working key, the AI actions say so and offer a retry button. Everything else works.
- Data is kept in `.jac/data/web/`. To start with no data, use `bin/neojac run web --fresh`.

## Layout

| Path | What it holds |
|---|---|
| `archwire.jac` | The spaces, the app, and the wires between modules |
| `model.jac` | The types and fixed lists that both the server and the pages use |
| `kitchen.jac` | The graph: ingredients, recipes, uses and plan entries, plus the walks over it (cost, allergens, loops, used-in, shopping) |
| `api.jac` | Endpoints for the larder and for recipes |
| `chef.jac` | The AI functions (`by llm()`) and their endpoints |
| `week.jac` | Endpoints for the week plan and the shopping list |
| `pages/`, `ui/`, `web.jac`, `styles/` | The browser pages, the shared components and the stylesheet |

Each module's bodies are in `impl/<module>.impl.jac`, as neojac's lint rules require.

## Check and test

```sh
bin/neojac check web
bin/neojac test
bin/neojac fmt --check .
```
