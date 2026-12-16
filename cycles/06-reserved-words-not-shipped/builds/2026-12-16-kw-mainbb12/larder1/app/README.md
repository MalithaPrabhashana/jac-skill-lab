# Larder

Recipes, costs, allergens and a week's shopping, with AI help. Built with neojac 0.6.11.

## Run it

```sh
export OPENAI_API_KEY=...                 # the AI features call OpenAI (gpt-4.1-mini, set in jac.toml)
JAC_LARDER_LISTEN=127.0.0.1:9900 neojac run larder
```

Open http://127.0.0.1:9900/, sign up, and start with the larder. Data is kept in
`.jac/data/larder/` (graph and accounts), so a reload or restart loses nothing.
`neojac build larder` writes one self-contained program to `dist/`.

## Layout

| File | What it holds |
|---|---|
| `archwire.jac` | The server space `api`, the browser space `site` (dom UI, no npm), the app `larder`, and the wires |
| `model.jac` | Types both sides share: views of ingredients, recipes, drafts, plan and shopping list |
| `kitchen.jac` | The graph: `Ingredient`, `Recipe`, `UsesIngredient`/`UsesRecipe` edges, `PlanEntry`; cost, allergens, loops, "used in", shopping |
| `chef.jac` | The model calls: reading a pasted recipe, suggesting substitutes |
| `svc.jac` | The endpoints, all `:prot`: each cook works only on their own root |
| `pages/` | Larder (`/`), recipes, a recipe, paste, week plan, shopping list, and the layout with sign-in |
| `ui.jac`, `styles/site.css` | Shared parts and the light and dark theme |

## Test

```sh
neojac test          # the graph logic: costs, loops, allergens, used-in, shopping
neojac check larder && neojac check --space site
```
