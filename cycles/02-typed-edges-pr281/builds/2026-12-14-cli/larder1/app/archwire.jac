graph layers {
    model | larder | chef;

    """The pages: sign-in, the larder, recipes, the week plan and the shopping list, and their parts."""
    layer site { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { larder | chef; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shapes: model --> site;
    edge Calls: larder | chef --> site;

    model ++> larder | pages.ingredients { Outcome, IngredientView }
    model ++> larder | pages.recipe { RecipeSummary, UseView, RecipeDetail }
    model ++> larder { AllergenSource, UsedInView, MealView, ShoppingLine, ShoppingList }
    model ++> chef { Outcome, DraftItem, RecipeDraft, DraftResult, Suggestion, SubstituteResult }
    larder ++> chef {
        Ingredient,
        Recipe,
        UNITS,
        ALLERGENS,
        clean_allergens,
        clean_steps,
        check_recipe,
        find_ingredient,
        find_recipe,
        allergen_paths,
        add_use,
    }
    model ++> pages.recipes { Outcome, RecipeSummary }
    model ++> pages.recipe { Outcome, IngredientView, SubstituteResult }
    model ++> pages.import {
        Outcome,
        IngredientView,
        RecipeSummary,
        DraftItem,
        RecipeDraft,
        DraftResult,
    }
    chef ++> pages.recipe { suggest_substitutes }
    chef ++> pages.import { parse_recipe, save_draft }
    larder ++> pages.import { list_ingredients, list_recipes }
    model ++> pages.plan { Outcome, RecipeSummary, MealView }
    model ++> pages.shopping { ShoppingList }
    larder ++> pages.plan { list_meals, list_recipes, add_meal, set_meal_servings, remove_meal }
    larder ++> pages.shopping { shopping_list }
    ui.kit ++> pages.plan { Spinner, ErrorBox, AllergenChips, money }
    ui.kit ++> pages.shopping { Spinner, ErrorBox, money, amount }
    ui.kit ++> pages.import { Spinner, ErrorBox, AllergenPicker, amount }
    larder ++> pages.ingredients {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    larder ++> pages.recipes { list_recipes, create_recipe }
    larder ++> pages.recipe {
        recipe_detail,
        list_ingredients,
        list_recipes,
        update_recipe,
        delete_recipe,
        add_use,
        set_use_quantity,
        remove_use,
    }
    ui.kit ++> pages.recipes { Spinner, ErrorBox, AllergenChips, money }
    ui.kit ++> pages.recipe { Spinner, ErrorBox, AllergenChips, money, amount }
    ui.kit ++> pages.ingredients { Spinner, ErrorBox, AllergenChips, AllergenPicker }
}
