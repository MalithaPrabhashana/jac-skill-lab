# Larder

Recipes and meal planning for home cooks. A recipe uses ingredients and other recipes,
to any depth. Larder works out each dish's cost per serving and every allergen it
contains, refuses a recipe that would contain itself, and adds up a shopping list for
the week. AI reads a pasted recipe into a draft you review, and suggests substitutes
for the ingredients that bring an allergen in.

Built with neojac 0.6.11: a native `api` space serves the endpoints and keeps each
user's graph; a React `site` space shows the pages. Both are one app, `kitchen`.

## Run it

```sh
neojac install                                  # once: the pages' npm packages
OPENAI_API_KEY=... neojac run kitchen           # http://127.0.0.1:8000/
JAC_KITCHEN_LISTEN=127.0.0.1:10000 neojac run kitchen
```

The AI features use OpenAI's API (`[llm]` in `jac.toml`, model `gpt-5.4-mini`) with the
key from `OPENAI_API_KEY` in the server's environment. Everything else works without it.
Data is kept in `.jac/data/kitchen/`; `neojac run kitchen --fresh` starts empty.

## Check and test

```sh
neojac check kitchen
NEOJAC_STORE_DIR=/tmp/larder-test-store neojac test
neojac fmt --check .
```

Run the tests with a store of their own. With neojac 0.6.11, an app build that follows
`neojac test` in the same store can fail with
`RuntimeError: what is known of larder.__jac_kept_Ingredient is read where it is not held`.
If that happens, build with a fresh store (`NEOJAC_STORE_DIR=<empty dir> neojac build kitchen`).

## Layout

| Where | What |
|---|---|
| `model.jac` | The values the server and pages pass each other; the units, allergens and days |
| `larder.jac`, `cookbook.jac`, `assist.jac`, `week.jac` | The rules: ingredients, recipes and their uses, the AI helpers, the week plan |
| `calls/` | The endpoints, each a thin call into the rules |
| `pages/`, `ui/kit.jac`, `web.jac`, `styles/` | The browser side |
