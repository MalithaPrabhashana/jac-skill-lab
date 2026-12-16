# Larder

Recipes and meal planning for home cooks, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Larder**: ingredients with a unit (g, ml or piece), a price per unit, and the allergens they
  contain (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: a recipe uses ingredients by quantity and other recipes by servings, to any depth.
  A use that would make a recipe contain itself is refused, naming the loop. Each recipe page shows
  its cost per serving, every allergen it contains and the route it comes in by, and every recipe
  that uses it, directly or not.
- **AI**: paste a recipe as text and review what the AI read (matched to your larder, new
  ingredients added on save); ask for substitutes for the ingredients that bring in an allergen.
- **Week plan and shopping list**: recipes on days with servings; the shopping list expands every
  used recipe and adds quantities up per ingredient, with the total cost.

Each account sees only its own larder, recipes and plan. Everything is kept by the server in
`.jac/data/web/` (or `JAC_WEB_DATA`), so a reload or a restart loses nothing.

## Run it

```sh
neojac install                         # once: the page's npm packages
OPENAI_API_KEY=... neojac run web      # http://127.0.0.1:8000/
```

`JAC_WEB_LISTEN=127.0.0.1:9300` listens elsewhere. The AI features use OpenAI through neojac's
`openai` llm plugin, with the model in `jac.toml` (`[llm.openai] model`); `JAC_LLM_MODEL`
overrides it where the server runs. Without a working key the app still runs, and each AI action
says why it failed and offers Retry.

## Layout

| Module | Owns |
|---|---|
| `kitchen.jac` | The graph: `Ingredient`, `Recipe`, `UsesIngredient` and `UsesRecipe` edges, plan nodes, and the walks for cost, allergens, loops and "used in" |
| `larder.jac`, `recipes.jac`, `planner.jac` | The endpoints each signed-in cook calls |
| `assistant.jac` | The `by llm()` functions and the endpoints around them |
| `model.jac` | The types the server and the pages trade |
| `pages/`, `ui/`, `web.jac`, `styles/` | The site |

`neojac test` runs the kitchen's tests; `neojac check web` checks the whole app.
