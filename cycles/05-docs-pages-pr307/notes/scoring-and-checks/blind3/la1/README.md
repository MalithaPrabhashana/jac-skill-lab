# Larder

Recipes and meal planning for home cooks, built with neojac 0.6.11.

- **Larder**: ingredients with a unit (g, ml or piece), a price per unit and their allergens
  (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: a recipe uses ingredients and other recipes (in servings), to any depth. Its page
  shows the cost per serving, every allergen with the used recipe and ingredient that brings it in,
  and every recipe that uses it, directly or not. A use that would make a recipe contain itself is
  refused, naming the loop (`Pizza dough → Margherita pizza → Pizza dough`).
- **AI**: paste a recipe and AI reads it into a draft matched against your larder, which you review
  and correct before it is saved; on a recipe, pick an allergen and AI suggests substitutes with a
  reason for each. Failures show a message and a Retry button.
- **Week plan and shopping list**: recipes on days with a number of servings; the shopping list
  expands every used recipe and adds up quantities and cost per ingredient.

Each account sees only its own data: everything hangs off the caller's own root in the app's kept
graph, and every lookup by id searches only that root.

## Layout

| Path | What it is |
|---|---|
| `archwire.jac` | The spaces (`api` native server, `site` browser pages), the app `larder`, and every wire |
| `model.jac` | The types the server and pages trade |
| `svc/store.jac` | The graph: `Ingredient`, `Recipe`, `UsesIngredient`, `UsesRecipe`, `PlanEntry`, `Cooks` |
| `svc/larder.jac`, `svc/recipes.jac`, `svc/ai.jac`, `svc/plan.jac` | The server's endpoints |
| `pages/` | One module per route; `pages/layout.jac` holds the sign-in guard and top bar |
| `ui/` | Shared components: the sign-in screen, the substitutes panel, small parts |
| `styles/site.css` | Light and dark themes (follows the system; the top bar switch overrides it) |

## Running it

The neojac binary is kept in `.tools/neojac` (not committed; release v0.6.11 for macOS arm64).

```sh
./.tools/neojac install      # once: the page's npm packages
./run.sh                     # builds and serves on http://127.0.0.1:9820/
```

`run.sh` reads only `OPENAI_API_KEY` from `../../../../../.env` (override the file with
`LARDER_ENV_FILE`, or set `OPENAI_API_KEY` yourself) and passes it to the server, which is the only
place the model is called. The model is `gpt-4.1-mini`, set under `[llm.openai]` in `jac.toml`.
Data is kept in `.jac/data/larder/`; `./run.sh --fresh` starts empty.

```sh
./.tools/neojac check larder     # type-check the whole app
./.tools/neojac test             # the graph logic: costs, allergen traces, loops, used-in, shopping list
./.tools/neojac build larder     # one self-contained program in dist/
```
