graph layers {
    model;

    """The server: the larder and its recipes, and the AI helpers that read and adapt them."""
    layer server { larder | ai | plan; }

    """The pages a browser shows, and the pieces they share."""
    layer site { web | ui.parts | ui.substitutes | pages.*; }
}

graph spaces {
    space api: native { larder | ai | plan; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    model ++> plan { DAYS, MealView, DayView, PlanView, ShoppingLine, ShoppingList }
    larder ++> plan { Recipe, Rollup, ingredients, find_recipe }
    include larder ++> plan { save_ingredient, save_recipe, use_ingredient, use_recipe }
    model ++> pages.plan { DAYS, PlanView, MealView, RecipeSummary, money, amount }
    model ++> pages.shopping { ShoppingList, money, amount }
    plan ++> pages.plan { get_plan, plan_meal, change_meal, drop_meal, clear_plan }
    plan ++> pages.shopping { shopping_list }
    larder ++> pages.plan { list_recipes }
    ui.parts ++> pages.plan | pages.shopping { Loading, Problem }
    model ++> ui.substitutes { SuggestionReply }
    model ++> pages.import {
        ALLERGENS,
        UNITS,
        IngredientView,
        RecipeSummary,
        RecipeView,
        DraftItem,
        Draft,
        DraftReply,
        amount,
    }
    ai ++> ui.substitutes { suggest_substitutes }
    ai ++> pages.import { read_pasted, save_draft }
    larder ++> pages.import { list_ingredients, list_recipes }
    ui.parts ++> ui.substitutes | pages.import { Loading, Problem }
    ui.substitutes ++> pages.recipe { Substitutes }
    edge Shared: model --> server | site;
    edge Api: server --> site;

    model ++> larder {
        ALLERGENS,
        UNITS,
        IngredientView,
        UseView,
        AllergenTrace,
        UsedInView,
        RecipeSummary,
        RecipeView,
    }
    model ++> pages.larder { ALLERGENS, UNITS, IngredientView, unit_price }
    larder ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    model ++> pages.index { RecipeSummary, RecipeView, money }
    model ++> pages.recipe { IngredientView, RecipeSummary, RecipeView, UseView, money, amount }
    model ++> ai {
        ALLERGENS,
        UNITS,
        DraftItem,
        Draft,
        DraftReply,
        Suggestion,
        SuggestionReply,
        RecipeView,
    }
    larder ++> ai {
        Ingredient,
        Recipe,
        Needs,
        Includes,
        ingredients,
        recipes,
        ingredient_named,
        recipe_named,
        find_ingredient,
        find_recipe,
        check_ingredient,
        check_recipe,
        clean_allergens,
        rollup,
        recipe_view,
    }
    larder ++> pages.index { list_recipes, save_recipe }
    larder ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        save_recipe,
        delete_recipe,
        use_ingredient,
        use_recipe,
        drop_use,
    }
    ui.parts ++> pages.larder | pages.index | pages.recipe { Loading, Problem, Allergens }
}
