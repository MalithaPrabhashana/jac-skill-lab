graph layers {
    catalog | larder | cookbook | chef | planner;

    """The parts pages are built from: forms, notices and the sign-in."""
    layer parts { ui.*; }

    """The pages: the larder, the recipes, the AI helpers, the week plan and the shopping list."""
    layer screens { pages.*; }

    web;
}

graph spaces {
    space api: native { larder | cookbook | chef | planner; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Shared: catalog --> parts | screens;
    edge Served: larder --> screens;
    edge Book: cookbook --> screens;
    edge Chef: chef --> screens;
    edge Plan: planner --> screens;
    edge Parts: parts --> screens;

    catalog ++> [
        larder { UNITS, ALLERGENS },
        cookbook { ALLERGENS },
        chef { UNITS, ALLERGENS },
        planner { DAYS },
    ]
    catalog ++> [
        pages.larder | pages.paste { UNITS },
        ui.kit { ALLERGENS },
        pages.plan { DAYS },
    ]
    larder ++> cookbook { Ingredient, own_ingredient, checked_name }
    larder ++> chef { Ingredient, own_ingredient, find_ingredient, checked_name, checked_fields }
    cookbook ++> chef {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        own_recipe,
        find_recipe,
        summary_of,
        RecipeSummary,
    }
    cookbook ++> planner {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        own_recipe,
        recipe_cost,
        checked_servings,
    }
    larder ++> planner { Ingredient }
    cookbook ++> pages.plan { RecipeSummary, list_recipes }
    planner ++> pages.plan {
        WeekPlan,
        PlanDay,
        PlanItem,
        week_plan,
        add_to_plan,
        change_plan_entry,
        remove_from_plan,
        clear_plan,
    }
    planner ++> pages.shopping { ShoppingList, shopping_list }
    planner ++> pages.index { Overview, overview }
    ui.kit ++> pages.index { Notice, Loading, money }
    cookbook ++> pages.paste { UseOption, use_options, RecipeSummary }
    chef ++> pages.paste { DraftItem, DraftRecipe, ParseResult, parse_recipe, save_draft }
    chef ++> pages.recipe { SubstituteResult, suggest_substitutes }
    larder ++> pages.larder { IngredientInfo, list_ingredients, add_ingredient, update_ingredient }
    cookbook ++> pages.larder { delete_ingredient }
    cookbook ++> pages.recipes { RecipeSummary, list_recipes, create_recipe }
    cookbook ++> pages.recipe {
        RecipeDetail,
        UseLine,
        UseOption,
        recipe_detail,
        use_options,
        set_use,
        remove_use,
        update_recipe,
        delete_recipe,
    }
    ui.auth ++> pages.layout { AuthForm }
    ui.kit ++> pages.larder { Notice, Loading, AllergenChips, AllergenPicker, money }
    ui.kit ++> pages.paste { Notice, Loading, AllergenPicker }
    ui.kit ++> pages.plan { Notice, Loading, money }
    ui.kit ++> pages.shopping { Notice, Loading, AllergenChips, money, qty }
    ui.kit ++> pages.recipes | pages.recipe { Notice, Loading, AllergenChips, money }
}
