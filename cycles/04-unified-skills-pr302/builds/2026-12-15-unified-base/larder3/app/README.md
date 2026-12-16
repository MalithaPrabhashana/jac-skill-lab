# Larder

A recipe and meal-planning web app for home cooks, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Accounts and the larder**: sign up, log in, log out. Ingredients have a unit (g, ml or piece), a price per unit and allergens from a fixed list (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: a name, servings and steps. A recipe uses ingredients (in their unit) and other recipes (in servings), to any depth. A use that would make a recipe contain itself is refused, and the message names the loop. Each recipe page shows its cost per serving, every allergen however deep, which used recipe brings each one in (with the chain down to the ingredient), and the recipes it is used in, directly or not.
- **AI**: paste a recipe as plain text and AI reads it into a draft. It matches ingredients and recipes you already have and proposes new ingredients with an estimated price and allergens. You review and edit the draft before saving. On a recipe page, pick an allergen and AI suggests substitutes for the ingredients that bring it in, each with a short reason.
- **Week plan and shopping list**: put recipes on days with a number of servings. The shopping list expands used recipes, adds quantities up per ingredient and shows the total cost. What you tick off is saved.

Every user sees only their own larder, recipes and plan. Everything is saved on the server, and the site has light and dark themes.

## Run it

You need neojac 0.6.11 on your `PATH`, or its path in `NEOJAC`.

```sh
neojac install                                   # once: the page's npm packages
OPENAI_API_KEY=sk-... ./run.sh                   # http://127.0.0.1:8000/
```

- `run.sh` keeps the data in `./data`. Set `JAC_LARDER_LISTEN` to listen elsewhere.
- The AI features read `OPENAI_API_KEY` from the environment. `LARDER_ENV=/path/to/.env ./run.sh` reads only that one variable from a `.env` file.
- The model is set in `jac.toml` under `[llm.openai]` (`gpt-5.4-mini`), or with `JAC_LLM_MODEL`. Without a key, or when the model fails, each AI action shows a clear message and a Retry button. The rest of the app keeps working.

## Tests

```sh
neojac test        # recipe costs and allergens in depth, loops, used-in, expansion, shopping list
neojac check larder
```

## How it is built

`archwire.jac` declares one app, `larder`. It runs the native space `api` and serves the browser space `site` (React).

| Module | Holds |
|---|---|
| `model.jac` | The shapes the server and the pages share (views of ingredients, recipes, drafts, meals, the shopping list) |
| `kitchen.jac` | Nodes `Ingredient` and `Recipe`, edges `UsesIngredient` and `UsesRecipe`, the `UsedIn` walker, and the endpoints for the larder and recipes: cost, allergens and loop checks to any depth |
| `chef.jac` | The AI: `read_recipe` and `find_swaps` are `by llm()` functions; `parse_recipe`, `save_draft` and `suggest_substitutes` are the endpoints that check what the model gives |
| `week.jac` | The `Meal` node and `Cooks` edge, the `Basket` of ticked items, the plan endpoints and the shopping list |
| `pages/`, `ui/`, `web.jac`, `styles/` | The site: the layout with sign-in, the larder, recipes, recipe, import, plan and shopping pages |

Every node hangs off the signed-in caller's own `root`, and every endpoint is `:prot`. An id a page sends is only ever looked up among the caller's own nodes, so one user can never read or change another's data.
