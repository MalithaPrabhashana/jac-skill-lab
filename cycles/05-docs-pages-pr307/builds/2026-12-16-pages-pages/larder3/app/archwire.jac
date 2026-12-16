graph layers {
    model;

    """The server: what each user keeps, and the endpoints that read and change it."""
    layer server { kept | larder | recipes | ai | week; }

    """The site: the pages, the parts they share, and the entry that holds them."""
    layer site { web | ui.parts | pages.*; }
}

graph spaces {
    space api: native { kept | larder | recipes | ai | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shapes: model --> server | site;
    edge Serves: server --> site;

    model ++> larder | pages.larder { IngredientView, Outcome }
    model ++> recipes { Outcome, RecipeSummary, RecipeDetail, UseView, AllergenSource, RecipeRef }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { RecipeDetail, IngredientView, RecipeSummary, Suggestion }
    kept ++> larder {
        ALLERGENS,
        UNITS,
        Ingredient,
        UsesIngredient,
        my_ingredients,
        find_ingredient,
        ingredient_named,
    }
    kept ++> recipes {
        ALLERGENS,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        my_recipes,
        find_recipe,
        recipe_named,
        find_ingredient,
        Cooks,
    }
    include kept ++> recipes { Ingredient }
    include kept ++> week { Ingredient, UsesIngredient, UsesRecipe }
    kept ++> week { Recipe, PlanEntry, Cooks, my_plan, find_entry, find_recipe, my_ingredients }
    recipes ++> week { needs_of, per_serving }
    model ++> week { Outcome, PlanEntryView, ShoppingLine, ShoppingList }
    model ++> pages.week { PlanEntryView, RecipeSummary }
    model ++> pages.shopping { ShoppingList }
    week ++> pages.week { week_plan, plan_meal, update_meal, remove_meal, clear_week }
    week ++> pages.shopping { shopping_list }
    recipes ++> pages.week { list_recipes }
    ui.parts ++> pages.week { money, amount, Loading, ErrorNote }
    ui.parts ++> pages.shopping { money, amount, Loading, ErrorNote }
    kept ++> ai {
        ALLERGENS,
        UNITS,
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        my_ingredients,
        ingredient_named,
        find_ingredient,
        find_recipe,
        recipe_named,
    }
    model ++> pages.paste { DraftItem, RecipeDraft }
    ai ++> pages.paste { parse_recipe, save_draft }
    ai ++> pages.recipe { suggest_substitutes }
    ui.parts ++> pages.paste { amount, Loading, ErrorNote, AllergenChips }
    model ++> ai { Outcome, DraftItem, RecipeDraft, DraftAnswer, Suggestion, SubstituteAnswer }
    larder ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    larder ++> pages.recipe { list_ingredients }
    recipes ++> pages.recipes { list_recipes, create_recipe }
    recipes ++> pages.recipe {
        recipe_detail,
        list_recipes,
        update_recipe,
        delete_recipe,
        add_use,
        remove_use,
    }
    ui.parts ++> pages.larder { money, Loading, ErrorNote, AllergenChips }
    ui.parts ++> pages.recipes { money, Loading, ErrorNote, AllergenChips }
    ui.parts ++> pages.recipe { money, amount, Loading, ErrorNote, AllergenChips }
}
