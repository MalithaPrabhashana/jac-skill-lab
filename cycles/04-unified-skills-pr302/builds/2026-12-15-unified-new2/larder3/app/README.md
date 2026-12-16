# Larder

A recipe and meal-planning web app for home cooks, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Accounts and the larder:** sign up, log in, log out. Ingredients have a unit (g, ml or piece), a price per unit and allergens (gluten, dairy, egg, nuts, soy, fish).
- **Recipes:** a recipe has a name, servings and steps, and uses ingredients and other recipes (in servings). A use that would make a recipe contain itself at any depth is refused, and the loop is named. The recipe page shows what it uses, its cost per serving, every allergen however deep, which used recipe brings each one in, and every recipe it is used in, directly or not.
- **AI (OpenAI):** paste a recipe and AI reads it into a draft that matches your larder's ingredients and proposes new ones. You review and edit the draft before it is saved. On a recipe page, pick an allergen to get substitutes with a short reason. AI failures show a plain message and a retry button.
- **Week plan and shopping list:** put recipes on days with a number of servings. The shopping list expands recipes used inside recipes, adds quantities up per ingredient, and shows the total cost.

Each cook's data hangs off their own graph root, so nobody sees anyone else's larder, recipes or plan. Everything is kept in `.jac/data/larder/` and survives restarts.

## Run it

```sh
scripts/run.sh                      # builds and serves on http://127.0.0.1:9660/
```

`scripts/run.sh` reads only `OPENAI_API_KEY` from the `.env` file five directories above the project, or from the file `LARDER_ENV` names. An `OPENAI_API_KEY` already set in the environment wins. `JAC_LARDER_LISTEN` changes the address. The model is set in `jac.toml` (`[llm.openai] model`).

The neojac binary is expected at `.tools/neojac-0.6.11/neojac`, which is not committed. Point `NEOJAC` elsewhere to use another copy. The first time, install the page's packages with `neojac install`.

## Layout

| Module | Space | What it owns |
|---|---|---|
| `store.jac` | api | Node and edge types: `Ingredient`, `Recipe`, `UsesIngredient`, `UsesRecipe`, `PlanItem`, `Plans` |
| `cookbook.jac` | api | Deep cost, allergen paths, loop detection, used-in, ingredient expansion (tests in `cookbook.test.jac`) |
| `larder.jac`, `recipes.jac`, `ai.jac`, `plan.jac` | api | The endpoints the pages call |
| `model.jac` | — | The shapes that cross between server and pages |
| `web.jac`, `pages/`, `ui/` | site | The React pages |

```sh
neojac check larder     # type-check the app
neojac test cookbook.jac
```
