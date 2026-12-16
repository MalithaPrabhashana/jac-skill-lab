graph layers {
    model;

    """The server: the caller's kitchen graph and the endpoints over it."""
    layer server { kitchen | larder | recipes | assistant | week; }

    """The pages a cook sees, and the parts they share."""
    layer screens { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { kitchen | larder | recipes | assistant | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | screens;
    edge Api: server --> screens;

    model ++> kitchen { ALLERGENS, IngredientView, RecipeRef, AllergenSource }
    model ++> recipes { ALLERGENS, Outcome, RecipeSummary, RecipeDetail, UseView }
    kitchen ++> recipes {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        find_ingredient,
        find_recipe,
        recipe_named,
        serving_cost,
        batch_cost,
        allergens_of,
        allergen_sources,
        used_in,
        loop_if_used,
        Plans,
    }
    model ++> larder { ALLERGENS, UNITS, IngredientView, Outcome }
    model ++> pages.larder { ALLERGENS, UNITS, IngredientView, Outcome }
    kitchen ++> larder {
        Ingredient,
        UsesIngredient,
        find_ingredient,
        ingredient_named,
        ingredient_view,
    }
    larder ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    larder ++> pages.recipe { list_ingredients }
    recipes ++> pages.index { list_recipes, save_recipe }
    recipes ++> pages.recipe {
        get_recipe,
        list_recipes,
        save_recipe,
        delete_recipe,
        set_use,
        remove_use,
    }
    model ++> pages.index { Outcome, RecipeSummary }
    model ++> pages.recipe {
        Outcome,
        IngredientView,
        RecipeSummary,
        RecipeDetail,
        UseView,
        qty_text,
    }
    model ++> assistant {
        ALLERGENS,
        UNITS,
        Outcome,
        Draft,
        DraftItem,
        DraftResult,
        Substitute,
        SubstituteResult,
        qty_text,
    }
    kitchen ++> assistant {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        find_ingredient,
        find_recipe,
        ingredient_named,
        recipe_named,
        allergen_paths,
    }
    larder ++> assistant { check_ingredient }
    model ++> week { ALLERGENS, DAYS, Outcome, PlanItem, ShoppingLine, ShoppingList }
    include kitchen ++> week { Ingredient, UsesIngredient, UsesRecipe }
    kitchen ++> week {
        Recipe,
        PlanEntry,
        Plans,
        find_ingredient,
        find_recipe,
        serving_cost,
        expand,
    }
    recipes ++> assistant { check_recipe }
    assistant ++> ui.substitutes { suggest_substitutes }
    assistant ++> pages.import { import_recipe, save_draft }
    larder ++> pages.import { list_ingredients }
    recipes ++> pages.import { list_recipes }
    model ++> ui.substitutes { SubstituteResult }
    model ++> pages.import {
        ALLERGENS,
        UNITS,
        Outcome,
        Draft,
        DraftItem,
        DraftResult,
        IngredientView,
        RecipeSummary,
    }
    ui.kit ++> ui.substitutes { Loading, Problem }
    ui.kit ++> pages.import { Chips, Loading, Problem }
    ui.substitutes ++> pages.recipe { Substitutes }
    week ++> pages.plan {
        list_plan,
        add_to_plan,
        set_plan_servings,
        remove_from_plan,
        clear_plan,
        shopping_list,
    }
    recipes ++> pages.plan { list_recipes }
    model ++> pages.plan { DAYS, Outcome, PlanItem, RecipeSummary, ShoppingList, qty_text }
    ui.kit ++> pages.plan { Chips, Loading, Problem, money }
    ui.kit ++> pages.index { Chips, Loading, Problem, money }
    ui.kit ++> pages.recipe { Chips, Loading, Problem, money }
    ui.kit ++> pages.larder { Chips, Loading, Problem, unit_price }
    ui.kit ++> pages.login { Problem }
    ui.kit ++> pages.layout { Loading }
}
