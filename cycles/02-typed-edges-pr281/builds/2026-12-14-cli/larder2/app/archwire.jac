graph layers {
    model | cookbook | chef | week | shell;

    """The pages: one for each address, and the layout around them."""
    layer screens { pages.*; }

    """The parts the pages are built from."""
    layer parts { ui.*; }
}

graph spaces {
    space api: native { cookbook | chef | week; }
    space site: browser { entry shell; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> screens;
    edge Served: cookbook | chef | week --> screens;
    edge Parts: parts --> screens;

    model ++> chef { ALLERGENS, UNITS, Outcome, Draft, DraftItem, Advice, Swap }
    cookbook ++> chef {
        Ingredient,
        Recipe,
        UsesIngredient,
        own_ingredient,
        own_recipe,
        allergen_map,
        clean_allergens,
        every_ingredient,
    }
    model ++> week { DAYS, Outcome, PlanEntry, PlanDay, Week, ShopLine, ShoppingList }
    cookbook ++> week { Ingredient, Recipe, UsesIngredient, UsesRecipe, own_recipe, serving_cost }
    model ++> cookbook {
        ALLERGENS,
        UNITS,
        Outcome,
        IngredientRow,
        RecipeRow,
        UseRow,
        Source,
        AllergenInfo,
        UsedInRow,
        RecipeDetail,
    }
    model ++> pages.ingredients { ALLERGENS, UNITS, Outcome, IngredientRow }
    model ++> pages.index { IngredientRow, RecipeRow, Week }
    cookbook ++> pages.ingredients { ingredients, save_ingredient, delete_ingredient }
    cookbook ++> pages.index { ingredients, recipes }
    week ++> pages.index { week_plan }
    ui.kit ++> pages.ingredients { Loading, Notice, Chips, unit_price, amount }
    ui.kit ++> pages.recipes { Loading, Notice, Chips, money }
    ui.kit ++> pages.recipe { Loading, Notice, Chips, money, amount, Retry }
    ui.kit ++> pages.paste { Loading, Notice, Retry, amount }
    model ++> pages.paste { ALLERGENS, UNITS, Outcome, Draft, DraftItem, IngredientRow }
    cookbook ++> pages.paste { ingredients }
    chef ++> pages.paste { draft_recipe, save_draft }
    chef ++> pages.recipe { substitutes }
    ui.kit ++> pages.plan { Loading, Notice, money, amount }
    ui.kit ++> pages.shopping { Loading, Notice, money, amount }
    model ++> pages.plan { DAYS, Outcome, RecipeRow, Week, PlanEntry }
    model ++> pages.shopping { ShoppingList, ShopLine }
    cookbook ++> pages.plan { recipes }
    week ++> pages.plan { week_plan, plan_recipe, set_planned, unplan, clear_week }
    week ++> pages.shopping { shopping_list, tick }
    model ++> pages.recipes { Outcome, RecipeRow }
    model ++> pages.recipe { Advice, Outcome, RecipeRow, IngredientRow, RecipeDetail, UseRow }
    cookbook ++> pages.recipes { recipes, save_recipe }
    cookbook ++> pages.recipe {
        recipe,
        ingredients,
        recipes,
        save_recipe,
        delete_recipe,
        add_use,
        update_use,
        remove_use,
    }
    ui.kit ++> pages.index { Notice, money }
}
