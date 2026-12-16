# Larder: the build request

Draft 1, 2026-12-14. Scouting app for the web-with-AI type. Same layout as StudyGraph's request; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Larder, a recipe and meal planning web app with AI, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it does:
Home cooks keep their recipes in Larder. A recipe uses ingredients, and it can also use other recipes, such as a sauce or a dough, which can use other recipes in turn. Larder works out what a dish costs and which allergens it contains however deep it goes, builds a shopping list for the week, and uses AI to turn a pasted recipe into a saved one and to suggest substitutes.

Features:

1. Accounts and the larder
   - Sign up, log in, log out
   - Add ingredients with a unit (g, ml or piece), a price per unit, and the allergens they contain, from a fixed list: gluten, dairy, egg, nuts, soy, fish

2. Recipes
   - Create a recipe with a name, a number of servings and its steps
   - A recipe lists what it uses, each with a quantity: an ingredient (in its unit) or another recipe (in servings of it)
   - Refuse a use that would make a recipe contain itself at any depth, and say which recipes form the loop
   - Recipe page: what it uses directly, its total cost per serving, every allergen it contains however deep, and which used recipe brings each allergen in
   - "Used in": every recipe that uses this one, directly or not

3. AI
   - Paste a recipe as plain text. AI turns it into a recipe with ingredients, quantities and steps, matching ingredients already in the larder and adding new ones. The user reviews it before it is saved
   - On a recipe page, pick an allergen and ask AI for substitutes for the ingredients that bring it in. Show each suggestion with a short reason

4. Week plan and shopping list
   - Put recipes on days of the week, with a number of servings
   - Shopping list: every ingredient the week needs, with used recipes expanded and quantities added up per ingredient, and the total cost

Design:
- Clean, responsive pages, light and dark mode
- Loading and error states for every AI action

Rules:
- Users only ever see their own larder, recipes and plans
- Save everything, so a page reload never loses data
- Handle AI failures with a clear message and a retry button

Build it step by step, in this order, and make sure each step works before moving on:
1. Accounts and the larder
2. Recipes, including recipes inside recipes
3. The AI features
4. Week plan and shopping list

{SETUP_LINE}

For the app's own AI features, use the OpenAI key in ~/Work/testing-apps/.env (OPENAI_API_KEY). Do not use the other keys in that file.

Do not use previously available data. Start with an empty context.
```
