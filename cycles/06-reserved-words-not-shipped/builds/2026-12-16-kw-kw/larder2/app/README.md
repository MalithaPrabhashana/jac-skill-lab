# Larder

Recipes and meal planning for home cooks. A recipe uses ingredients and other recipes (a sauce, a
dough), to any depth. Larder works out a dish's cost per serving and every allergen it holds and
where each comes from, turns a week plan into one shopping list, and uses AI to read a pasted recipe
and to suggest allergen substitutes.

Built with neojac 0.6.11 (a React browser space served by one native server).

## Run it

```sh
neojac install                                   # once: the page's npm packages
OPENAI_API_KEY=... neojac run larder             # http://127.0.0.1:8000/
JAC_LARDER_LISTEN=127.0.0.1:10020 neojac run larder   # another address
neojac run larder --fresh                        # start with no data (the old data is set aside)
```

The AI features use OpenAI's API (`gpt-5.4-mini`, set in `jac.toml` under `[llm.openai]`). The key
is read from `OPENAI_API_KEY` in the server's environment; without it the app runs, and each AI
action says the key is missing and offers a retry.

`neojac build larder` writes one program, `dist/larder-<platform>`, with the pages inside it. Its
data lives in `.jac/data/larder`, or wherever `JAC_LARDER_DATA` says.

## Check it

```sh
neojac check larder
neojac test
neojac fmt --check .
```

## Where things are

| File | What it holds |
|---|---|
| `archwire.jac` | The spaces, the app, the layers and every import between modules |
| `model.jac` | Types both sides use: views of ingredients, recipes, drafts, plans, the shopping list |
| `kitchen.jac` | The graph (ingredients, recipes, the uses between them, the week) and costs, allergens, loops and shopping |
| `chef.jac` | The AI functions (`by llm()`) and turning their answers into drafts |
| `api.jac` | The endpoints, each working only on the signed-in cook's own root |
| `pages/`, `ui/`, `web.jac`, `styles/` | The pages |
