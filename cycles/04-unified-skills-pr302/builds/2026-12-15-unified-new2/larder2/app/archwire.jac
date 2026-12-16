graph layers {
    model;

    """The server: each cook's kept graph, and the endpoints over it."""
    layer server { larder | recipes | ai | plan; }

    """The browser: the entry, the pages and the parts they share."""
    layer screens { web | ui.kit | ui.substitutes | pages.*; }
}

graph spaces {
    space api: native { larder | recipes | ai | plan; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | screens;
    edge Calls: server --> screens;

    model ++> larder { UNITS, ALLERGENS, Outcome, IngredientView }
    model ++> recipes {
        ALLERGENS,
        Outcome,
        UseView,
        AllergenSource,
        AllergenView,
        RecipeLink,
        RecipeSummary,
        RecipeDetail,
    }
    larder ++> recipes {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Planned,
        done,
        refused,
        clean_name,
        find_ingredient,
    }

    model ++> ai {
        UNITS,
        ALLERGENS,
        Outcome,
        DraftItem,
        RecipeDraft,
        DraftResult,
        Substitution,
        SubstituteResult,
    }
    larder ++> ai {
        Ingredient,
        Recipe,
        UsesIngredient,
        done,
        refused,
        clean_name,
        find_ingredient,
        ingredient_named,
    }
    recipes ++> ai { find_recipe, allergens_of, check_recipe, clean_steps }

    model ++> plan { DAYS, Outcome, PlanEntryView, ShoppingItem, ShoppingList }
    larder ++> plan { Recipe, PlanEntry, UsesIngredient, UsesRecipe, Planned, done, refused }
    recipes ++> plan { find_recipe, total_cost, ingredient_quantity, recipe_servings_used }
    include larder ++> plan { Ingredient }

    model ++> pages.plan { DAYS, Outcome, PlanEntryView, RecipeSummary }
    model ++> pages.shopping { ShoppingList }
    recipes ++> pages.plan { list_recipes }
    plan ++> pages.plan { week_plan, add_to_plan, update_plan_entry, remove_from_plan, clear_plan }
    plan ++> pages.shopping { shopping_list }
    ui.kit ++> pages.plan { Problem, Spinner, money, amount }
    ui.kit ++> pages.shopping { Problem, Spinner, money, amount }
    model ++> pages.larder { UNITS, ALLERGENS, Outcome, IngredientView }
    model ++> pages.index { Outcome, RecipeSummary }
    model ++> pages.recipe {
        Outcome,
        IngredientView,
        RecipeSummary,
        RecipeDetail,
        UseView,
        AllergenSource,
    }
    larder ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    larder ++> pages.recipe { list_ingredients }
    recipes ++> pages.index { list_recipes, create_recipe }
    recipes ++> pages.recipe {
        list_recipes,
        recipe_detail,
        set_use,
        remove_use,
        update_recipe,
        delete_recipe,
    }
    model ++> pages.import {
        UNITS,
        ALLERGENS,
        Outcome,
        IngredientView,
        DraftItem,
        RecipeDraft,
        DraftResult,
    }
    model ++> ui.substitutes { Substitution, SubstituteResult }
    larder ++> pages.import { list_ingredients }
    ai ++> pages.import { read_pasted_recipe, save_draft }
    ai ++> ui.substitutes { suggest_substitutes }
    ui.kit ++> pages.import { Problem, Spinner, Chips, unit_price, amount }
    ui.kit ++> ui.substitutes { Problem, Spinner }
    ui.substitutes ++> pages.recipe { Substitutes }
    ui.kit ++> pages.larder { Problem, Spinner, Chips, unit_price }
    ui.kit ++> pages.index { Problem, Spinner, Chips, money }
    ui.kit ++> pages.recipe { Problem, Spinner, Chips, money, amount }
}
