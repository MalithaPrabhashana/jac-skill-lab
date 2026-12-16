# Larder

Recipes, what they cost and which allergens they contain at any depth, a week plan and its shopping list, with AI that reads a pasted recipe and suggests substitutes for an allergen.

Built with neojac 0.6.11. The binary is kept in `.tools/neojac`, which git ignores.

## Run it

```sh
.tools/neojac install                       # once: the page's npm packages
export OPENAI_API_KEY=...                   # the AI features need it where the server runs
JAC_LARDER_LISTEN=127.0.0.1:9860 .tools/neojac run larder --release
```

Then open http://127.0.0.1:9860/ and sign up.

Use `--release`. Under neojac 0.6.11 the default (per-unit) build of this app stops with an
internal compiler error (`what is known of larder.__jac_endpoint_list_ingredients is read where it
is not held`). The whole-program `--release` build does not, and neojac 0.6.14 builds it either way.

The AI model is set in `jac.toml` under `[llm.openai]` (`gpt-5.4-mini`).

## Layout

| Module | What it holds |
|---|---|
| `model.jac` | The types the server and the pages share, the allergen, unit and day lists |
| `larder.jac` | Ingredients and recipes under each user's root, the `Needs` and `Includes` edges, and the walkers that roll up cost, allergens and quantities, find loops and list "used in" |
| `ai.jac` | `read_recipe` and `find_swaps`, answered `by llm()`, and the endpoints around them |
| `plan.jac` | Meals on days of the week and the shopping list |
| `pages/`, `ui/`, `web.jac`, `styles/` | The browser pages |

## Test

```sh
.tools/neojac test
```
