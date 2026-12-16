# Larder

Recipes and meal planning for home cooks, built with neojac 0.6.11.

- **Larder**: ingredients with a unit (g, ml or piece), a price per unit and allergens.
- **Recipes**: a recipe uses ingredients and other recipes (in servings of them), at any depth.
  Cost per serving and allergens are worked out however deep it goes; a use that would make a
  recipe contain itself is refused, naming the loop. "Used in" lists every recipe that uses it.
- **AI**: paste a recipe as text and review the draft before saving; ask for substitutes for an
  allergen on any recipe page.
- **Week plan and shopping list**: recipes on days with servings, and every ingredient the week
  needs with used recipes expanded, quantities added up, and the total cost.

Each account sees only its own larder, recipes and plan. Everything is kept by the server in
`.jac/data/larder`.

## Run it

```sh
.tools/neojac install                      # once: the page's npm packages
OPENAI_API_KEY=... JAC_LARDER_LISTEN=127.0.0.1:9940 .tools/neojac run larder
```

The AI features use OpenAI's `gpt-5.4-mini` (`[llm.openai]` in `jac.toml`; `JAC_LLM_MODEL`
overrides it). Without a working key the rest of the app works and the AI actions say so.

## Check and test

```sh
.tools/neojac check larder
.tools/neojac test
```

`.tools/neojac` is the neojac 0.6.11 binary for macOS on Apple silicon, from the v0.6.11 release;
it is not committed.
