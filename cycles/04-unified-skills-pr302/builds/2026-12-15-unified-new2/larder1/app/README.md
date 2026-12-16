# Larder

A recipe and meal-planning web app, built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

- **Larder**: ingredients with a unit (g, ml, piece), a price per unit and allergens
  (gluten, dairy, egg, nuts, soy, fish).
- **Recipes**: a recipe uses ingredients and other recipes (by servings), to any depth. Loops are
  refused, naming the recipes that form them. A recipe's page shows its cost per serving, every
  allergen with the ingredients and used recipes that bring it in, and every recipe that uses it.
- **AI**: paste a recipe as text and review the draft before it is saved; ask for substitutes for
  the ingredients that bring an allergen in.
- **Week plan and shopping list**: recipes on days with servings; the list expands used recipes,
  adds up each ingredient and totals the cost.

Each account sees only its own larder, recipes and plan. Everything is kept in `.jac/data/larder/`.

## Run it

```sh
neojac install                         # once: the page's npm packages
export OPENAI_API_KEY=...              # for the AI features
JAC_LARDER_LISTEN=127.0.0.1:9620 neojac run larder
```

Open http://127.0.0.1:9620/ and sign up. The model is set in `jac.toml` (`[llm.openai]`).

## Layout

| Path | What it holds |
|---|---|
| `kitchen.jac` | The graph: `Ingredient`, `Recipe`, `UsesIngredient`, `UsesRecipe`, `PlanItem`, `Cooks` |
| `larder.jac`, `cookbook.jac`, `assist.jac`, `week.jac` | The server's endpoints |
| `model.jac` | The types the server and the pages share |
| `pages/`, `ui/`, `web.jac`, `styles/` | The browser space (React) |
| `impl/`, `*.test.jac` | Bodies and tests (`neojac test`) |
