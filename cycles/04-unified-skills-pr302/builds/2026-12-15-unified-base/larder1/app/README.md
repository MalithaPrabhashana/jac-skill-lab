# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Accounts and the larder**: sign up, log in, log out; ingredients with a unit (g, ml or piece),
  a price per unit and allergens (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: a recipe uses ingredients and other recipes (in servings of them), to any depth.
  A use that would make a recipe contain itself is refused, naming the loop. A recipe's page shows
  its cost per serving, every allergen however deep with the used recipe that brings it in, and
  every recipe it is used in, directly or not.
- **AI** (OpenAI, `gpt-5.4-mini`): paste a recipe as text and review the draft (matched larder
  ingredients and new ones) before it is saved; ask for substitutes for an allergen on a recipe's
  page. AI failures show a message with a Retry button.
- **Week plan and shopping list**: recipes on days with servings; the shopping list expands used
  recipes, adds quantities up per ingredient and totals the cost.

Every user sees only their own data: it lives under their own graph root, and every endpoint is
`:prot` (signed-in callers only). The graph is kept in `.jac/data/larder/`, so a reload or a
restart loses nothing.

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | Spaces (`api` native server, `site` browser), the `larder` app, and the wires between modules |
| `model.jac` | Types shared by server and pages |
| `larder.jac` | The server: nodes `Ingredient`, `Recipe`, `PlanEntry`; edges `UsesIngredient`, `UsesRecipe`, `Plans`; the `UsedIn` walker; endpoints |
| `chef.jac` | The AI functions (`by llm()`) and their endpoints |
| `pages/` | `login`, `index` (recipes), `larder`, `recipe/:id`, `paste` (AI import), `plan`, and the `layout` |
| `ui/kit.jac` | Spinner, error box with retry, theme switch, formatting |
| `styles/site.css` | Light and dark themes, responsive layout |

Bodies live in the `impl/` annexes, as neojac's lint rules require.

## Running

```sh
# neojac 0.6.11 is expected at .tools/neojac/neojac (or set NEOJAC=/path/to/neojac)
.tools/neojac/neojac install        # once: the page's npm packages
scripts/run.sh                      # http://127.0.0.1:9420/
```

`scripts/run.sh` reads only `OPENAI_API_KEY` from `ENV_FILE` (default
`~/Work/testing-apps/.env`) unless it is already set, and listens on
`JAC_LARDER_LISTEN` (default `127.0.0.1:9420`). `scripts/run.sh --fresh` starts with empty data.
