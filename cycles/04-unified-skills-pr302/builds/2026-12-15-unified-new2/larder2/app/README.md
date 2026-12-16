# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

Home cooks keep their ingredients and recipes here. A recipe can use other recipes (a sauce, a
dough), to any depth. Larder works out each dish's cost per serving and every allergen it holds,
and which used recipe brings each allergen in. It refuses a use that would make a recipe contain
itself, and names the loop. It shows where a recipe is used, builds the week's shopping list, and
uses AI to read a pasted recipe and to suggest allergen substitutes.

## Run it

```sh
neojac install                                   # once: the page's npm packages
OPENAI_API_KEY=... JAC_LARDER_LISTEN=127.0.0.1:9640 neojac run larder
```

Then open http://127.0.0.1:9640/ and sign up. Data is kept in `.jac/data/larder/`, so a reload or a
restart loses nothing. `neojac run larder --fresh` starts with no data (the old data is moved
aside, not deleted).

The AI features use OpenAI through neojac's `openai` plugin. The model is set in `jac.toml`
(`gpt-5.4-mini`); `JAC_LLM_MODEL` overrides it.

## Layout

| Module | What it holds |
|---|---|
| `model.jac` | The types the server and the pages share, and the fixed lists of units, allergens and days |
| `larder.jac` | The kept graph (ingredients, recipes, uses, plan entries) and the ingredient endpoints |
| `recipes.jac` | Recipes, their uses, loop refusal, cost and allergens at any depth, and "used in" |
| `ai.jac` | The `by llm()` functions: reading a pasted recipe, and suggesting substitutes |
| `plan.jac` | The week plan and the shopping list |
| `pages/`, `ui/`, `web.jac` | The React pages, shared parts and the entry |

Every endpoint is `:prot`. Each cook's data hangs off their own root, so one cook never reaches
another cook's data.

## Check and test

```sh
neojac check larder
neojac test
neojac fmt --check .
```
