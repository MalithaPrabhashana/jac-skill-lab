graph layers {
    model;

    """The server: what each cook keeps, and the endpoints their pages call."""
    layer kitchen { store | cookbook | larder | recipes | ai | plan; }

    """The pages a cook sees in the browser, and the pieces they are built from."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { store | cookbook | larder | recipes | ai | plan; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shapes: model --> kitchen | site;
    edge Calls: kitchen --> site;

    model ++> larder | pages.larder { Outcome, IngredientView }
    model ++> pages.index { IngredientView, RecipeSummary, PlanEntry }
    model ++> recipes {
        Outcome,
        RecipeSummary,
        UseView,
        AllergenSource,
        UsedInView,
        RecipeDetail,
        Choice,
    }
    model ++> pages.recipes { Outcome, RecipeSummary }
    model ++> pages.recipe {
        Outcome,
        IngredientView,
        RecipeDetail,
        UseView,
        Choice,
        Substitute,
        SubstituteResult,
    }
    store ++> larder {
        UNITS,
        ALLERGENS,
        Ingredient,
        UsesIngredient,
        my_ingredients,
        find_ingredient,
        find_ingredient_named,
    }
    store ++> cookbook { ALLERGENS, Ingredient, Recipe, UsesIngredient, UsesRecipe }
    store ++> recipes {
        ALLERGENS,
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Plans,
        my_recipes,
        find_recipe,
        find_recipe_named,
        find_ingredient,
    }
    cookbook ++> recipes {
        ingredient_uses,
        recipe_uses,
        per_serving,
        total_cost,
        cost_of,
        allergen_paths,
        allergens_of,
        loop_if_used,
        users_of,
    }
    larder ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    larder ++> pages.index | pages.recipe { list_ingredients }
    recipes ++> pages.index { list_recipes }
    recipes ++> pages.recipes { list_recipes, create_recipe }
    recipes ++> pages.recipe {
        get_recipe,
        recipe_choices,
        update_recipe,
        delete_recipe,
        add_use,
        remove_use,
    }
    model ++> ai { Outcome, DraftItem, Draft, DraftResult, Substitute, SubstituteResult }
    model ++> pages.import { Outcome, IngredientView, DraftItem, Draft, DraftResult }
    store ++> ai {
        UNITS,
        ALLERGENS,
        Ingredient,
        Recipe,
        UsesIngredient,
        my_ingredients,
        find_ingredient,
        find_ingredient_named,
        find_recipe,
        find_recipe_named,
    }
    cookbook ++> ai { allergen_paths }
    ai ++> pages.import { parse_recipe, save_draft }
    ai ++> pages.recipe { suggest_substitutes }
    larder ++> pages.import { list_ingredients }
    ui.kit ++> pages.import { ALLERGEN_LIST, qty, unit_price, Chips, ErrorBox }
    ui.kit ++> pages.larder { ALLERGEN_LIST, unit_price, Chips, Spinner, ErrorBox, Empty }
    ui.kit ++> pages.index { Spinner, ErrorBox, money }
    ui.kit ++> pages.recipes { money, Chips, Spinner, ErrorBox, Empty }
    ui.kit ++> pages.recipe { money, qty, Chips, Spinner, ErrorBox, Empty }
    model ++> plan { Outcome, PlanEntry, ShoppingItem, ShoppingList }
    model ++> pages.plan { Outcome, PlanEntry, Choice }
    model ++> pages.shopping { ShoppingList }
    store ++> plan { Recipe, PlanItem, Plans, find_recipe }
    cookbook ++> plan { Need, per_serving, cost_of, needs_of }
    plan ++> pages.plan { list_plan, add_to_plan, set_plan_servings, remove_from_plan, clear_plan }
    recipes ++> pages.plan { recipe_choices }
    plan ++> pages.shopping { shopping_list }
    ui.kit ++> pages.plan { DAY_NAMES, money, qty, Spinner, ErrorBox }
    ui.kit ++> pages.shopping { money, qty, unit_price, Spinner, ErrorBox, Empty }
    plan ++> pages.index { list_plan }
}
