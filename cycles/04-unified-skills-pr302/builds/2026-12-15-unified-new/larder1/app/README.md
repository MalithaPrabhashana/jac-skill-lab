# Larder

A recipe and meal-planning web app built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Larder**: ingredients with a unit (g, ml, piece), a price per unit and allergens (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: use ingredients and other recipes, at any depth. Cost per serving, allergens with the recipe that brings each one in, and "used in". A use that would make a recipe contain itself is refused, naming the loop.
- **AI** (OpenAI): paste a recipe as text, review the draft, save it; ask for substitutes for an allergen.
- **Week plan and shopping list**: recipes on days with servings; the list expands used recipes and adds up each ingredient, with the total cost.

## Run it

The neojac 0.6.11 binary lives in `.tools/neojac` (not committed). From this directory:

```sh
.tools/neojac install                       # once: the page's npm packages
export OPENAI_API_KEY=...                   # for the AI features
JAC_WEB_LISTEN=127.0.0.1:9521 .tools/neojac run web
```

Then open http://127.0.0.1:9521/. Data is kept in `.jac/data/web/` and survives restarts.

```sh
.tools/neojac check     # type-check every module
.tools/neojac test      # graph logic: costs, allergens, loops, used-in, shopping expansion
```

The model is set in `jac.toml` under `[llm.openai]` (`gpt-5.4-mini`); `JAC_LLM_MODEL` overrides it.

## Layout

| Module | Space | Owns |
|---|---|---|
| `catalog.jac` | both | Units, allergens, days |
| `larder.jac` | api | Ingredients |
| `cookbook.jac` | api | Recipes, uses, cost, allergens, loop check, used-in |
| `chef.jac` | api | AI: reading pasted recipes, substitutes |
| `planner.jac` | api | Week plan, shopping list, home summary |
| `web.jac`, `pages/`, `ui/` | site | The React pages |

`archwire.jac` declares the spaces, the app (`web`) and every wire between modules.
