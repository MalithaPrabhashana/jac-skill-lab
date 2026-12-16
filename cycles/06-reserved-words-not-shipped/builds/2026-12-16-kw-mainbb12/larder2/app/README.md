# Larder

Recipes, nested recipes (sauces, doughs), cost per serving, allergens at any depth, a week plan
and its shopping list, with AI to import a pasted recipe and to suggest allergen substitutes.

Built with neojac 0.6.11.

## Run

```sh
neojac install                                   # once: the page's npm packages
OPENAI_API_KEY=... JAC_WEB_LISTEN=127.0.0.1:9920 neojac run web
```

Open http://127.0.0.1:9920/ and sign up. Data is kept in `.jac/data/web/` and survives restarts.

The AI features use OpenAI (`[llm.openai]` in `jac.toml`, model `gpt-5.4-mini`); override the
model with `JAC_LLM_MODEL`. Without a working key, the AI actions show an error with a retry
button and everything else keeps working.

## Check and test

```sh
neojac check web     # quiet when right
neojac test          # cost, allergens, loops, used-in, shopping list
neojac build web     # dist/web-<platform>, one program with the pages inside
```

## Layout

| Module | Owns |
|---|---|
| `store.jac` | Node and edge types: Ingredient, Recipe, UsesIngredient, UsesRecipe, PlanEntry, Planned |
| `larder.jac` | Ingredients |
| `recipes.jac` | Recipes, uses, cost, allergens and their sources, used-in, loop refusal |
| `ai.jac` | Reading a pasted recipe into a draft, saving it, substitutes |
| `plan.jac` | Week plan and shopping list |
| `model.jac` | Shapes the server and the pages exchange |
| `pages/`, `ui/`, `web.jac` | The browser side |
