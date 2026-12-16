# Larder

Recipes and meal planning for home cooks, built with neojac 0.6.11. A recipe uses ingredients and
other recipes, to any depth; Larder works out its cost per serving and its allergens, refuses a
recipe that would contain itself, plans a week and adds up the shopping list. An AI reads a
pasted recipe into a draft to review, and suggests substitutes for an allergen.

## Run it

```sh
neojac install                                   # once: the pages' npm packages
OPENAI_API_KEY=... JAC_LARDER_LISTEN=127.0.0.1:8000 neojac run larder
```

Open the address it prints and sign up. Data is kept in `.jac/data/larder/`.
The AI model is set in `jac.toml` under `[llm.openai]`.

## Check and test

```sh
neojac check
neojac test
neojac fmt --check .
```

## Layout

| Module | What it holds |
|---|---|
| `model.jac` | Types the server and pages share |
| `store.jac` | The graph: ingredients, recipes, uses, meals; cost, allergens, loops, used-in |
| `kitchen.jac` | Endpoints for the larder and recipes |
| `ai.jac` | Reading a pasted recipe and suggesting substitutes |
| `week.jac` | The week plan and the shopping list |
| `web.jac`, `pages/`, `ui/` | The browser pages |
