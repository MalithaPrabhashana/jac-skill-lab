# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Home cooks keep ingredients (unit, price per unit, allergens) and recipes that use ingredients and
other recipes, to any depth. Larder works out each recipe's cost per serving and every allergen it
contains, with the used recipe that brings it in, refuses a use that would make a recipe contain
itself (naming the loop), lists what a recipe is used in, plans the week and builds the shopping
list. AI reads a pasted recipe into a draft to review, and suggests substitutes for an allergen.

## Run it

```sh
neojac install                                   # once: the page's npm packages
OPENAI_API_KEY=... JAC_LARDER_LISTEN=127.0.0.1:9340 neojac run larder
```

Then open http://127.0.0.1:9340/ and sign up. The AI features need `OPENAI_API_KEY` in the
server's environment; the model is set under `[llm.openai]` in `jac.toml` (`gpt-5.4-mini`) and can
be overridden with `JAC_LLM_MODEL`. Without a working key the AI pages show the error with a
retry button; everything else works.

Data is kept in `.jac/data/larder/` (`graph.db`, `accounts.db`). `neojac run larder --fresh` sets
it aside and starts empty.

## Layout

| Module | Space | What it holds |
|---|---|---|
| `model.jac` | both | Allergens, units, days, and the shapes that cross between server and pages |
| `cookbook.jac` | `api` | Ingredients, recipes and their typed edges; loop and used-in walkers; deep cost and allergens |
| `chef.jac` | `api` | The two `by llm()` functions and the endpoints around them |
| `week.jac` | `api` | The plan (days and `Planned` edges) and the expanded shopping list |
| `shell.jac`, `pages/`, `ui/` | `site` | The React pages, the layout with the sign-in guard and theme switch |

Every endpoint is `:prot` and works on the caller's own `root`, so each account sees only its own
larder, recipes and plan.

## Check and test

```sh
neojac check
neojac test
```
