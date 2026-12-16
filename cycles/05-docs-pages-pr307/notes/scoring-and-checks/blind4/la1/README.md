# Larder

A recipe and meal-planning web app, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Recipes use ingredients and other recipes (a sauce, a dough), to any depth. Larder works out a
dish's cost per serving and every allergen it contains however deep it goes, refuses a use that
would make a recipe contain itself (and names the loop), lists every recipe a recipe is used in,
plans the week and builds the shopping list. AI reads a pasted recipe into a draft you review
before saving, and suggests substitutes for the ingredients that bring an allergen in.

## Run it

```sh
neojac install                 # once: the page's npm packages
./run.sh /path/to/.env         # reads only OPENAI_API_KEY from that file
```

Then open http://127.0.0.1:9920/ and sign up. `run.sh` uses the neojac 0.6.11 binary in
`.tools/neojac-0.6.11/` when it is there (it is git-ignored), else `neojac` on the PATH. Without
`OPENAI_API_KEY` everything works except the two AI actions, which show an error with a retry
button. Data is kept in `.jac/data/larder/`; `neojac run larder --fresh` starts empty.

## Layout

| Module | What it holds |
|---|---|
| `model.jac` | The values that cross between server and pages, and the fixed lists (units, allergens, days) |
| `kitchen.jac` | The graph: `Ingredient`, `Recipe`, `PlanEntry` nodes; `UsesIngredient`, `UsesRecipe`, `Plans` edges; cost, allergen, loop, "used in" and expansion logic |
| `larder.jac`, `recipes.jac`, `week.jac` | The signed-in endpoints for the larder, recipes and the week plan |
| `assistant.jac` | The AI endpoints (`by llm()` with the `openai` plugin, model in `jac.toml`) |
| `pages/`, `ui/`, `web.jac`, `styles/` | The React pages, shared components and the light/dark style sheet |

Every node hangs off the signed-in caller's own `root`, and ids from a page are looked up only
among the caller's own nodes, so users only ever see their own larder, recipes and plans.

## Check and test

```sh
neojac check larder
neojac test
neojac fmt --check .
```
