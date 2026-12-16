graph layers {
    """The server: the caller's larder, recipes, week plan and the AI that reads and adapts recipes."""
    layer kitchen { model | larder | recipes | chef | planner; }
    """The pages a cook uses, and the parts they are drawn with."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { larder | recipes | chef | planner; }
    space web: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve web; }
}

graph import {
    """The pages call the server and show the shapes it gives."""
    edge Serves: kitchen --> site;

    model ++> larder | pages.larder { IngredientInfo, ALLERGENS, UNITS }
    model ++> recipes {
        ALLERGENS,
        RecipeSummary,
        RecipeDetail,
        UseInfo,
        Carrier,
        AllergenSource,
        UsedIn,
        Choice,
    }
    larder ++> recipes {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Plans,
        clean_name,
        find_ingredient,
        my_ingredients,
    }
    larder ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    model ++> chef { ALLERGENS, UNITS, DraftItem, DraftRecipe, Suggestion, RecipeSummary }
    larder ++> chef {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        clean_name,
        check_ingredient,
        find_ingredient,
        ingredient_named,
        my_ingredients,
    }
    recipes ++> chef {
        my_recipes,
        find_recipe,
        recipe_named,
        check_servings,
        clean_steps,
        allergen_chains,
        summary,
    }
    model ++> planner { DAYS, Meal, PlanDay, ShoppingLine, WeekPlan }
    larder ++> planner { Ingredient, Recipe, PlanItem, Plans }
    recipes ++> planner { find_recipe, total_cost, expand }
    model ++> pages.plan { DAYS, WeekPlan, Meal, RecipeSummary }
    planner ++> pages.plan { get_plan, add_to_plan, update_plan_item, remove_from_plan, clear_plan }
    recipes ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan { Loading, ErrorBox, money, qty, problem }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { RecipeDetail, UseInfo, Suggestion }
    model ++> pages.import { DraftRecipe, DraftItem, ALLERGENS, UNITS }
    chef ++> pages.recipe { suggest_substitutes }
    chef ++> pages.import { draft_recipe, save_draft }
    ui.kit ++> pages.import { Loading, ErrorBox, AllergenChips, AllergenPicker, qty, problem }
    recipes ++> pages.recipes { list_recipes, create_recipe }
    recipes ++> pages.recipe { get_recipe, update_recipe, delete_recipe, set_use, remove_use }
    ui.kit ++> pages.recipes { Loading, ErrorBox, AllergenChips, money, problem }
    ui.kit ++> pages.recipe { Loading, ErrorBox, AllergenChips, money, qty, problem }
    ui.kit ++> pages.layout { Loading }
    ui.kit ++> pages.login { ErrorBox, problem }
    ui.kit ++> pages.larder {
        Loading,
        ErrorBox,
        AllergenChips,
        AllergenPicker,
        unit_price,
        problem,
    }
}
