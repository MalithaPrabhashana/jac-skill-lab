graph layers {
    model;

    """What the server keeps and answers: each user's larder and recipes, and the AI helpers."""
    layer server { kitchen | assist | planner; }

    """What the browser shows: the entry, the pages and the parts they are drawn with."""
    layer screens { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { kitchen | assist | planner; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | screens;
    edge Serves: server --> screens;

    model ++> assist {
        UNITS,
        ALLERGENS,
        DraftItem,
        Draft,
        Substitute,
        SubstituteAnswer,
        RecipeDetail,
    }
    kitchen ++> assist {
        Ingredient,
        Recipe,
        clean_name,
        check_ingredient,
        check_recipe,
        find_ingredient,
        find_recipe,
        ingredient_named,
        recipe_named,
        allergens_of,
        traces,
        use_ingredient,
        use_recipe,
        detail,
    }

    model ++> kitchen {
        IngredientInfo,
        UNITS,
        ALLERGENS,
        RecipeSummary,
        UseLine,
        AllergenSource,
        AllergenInfo,
        UsedIn,
        RecipeDetail,
    }
    model ++> pages.ingredients { IngredientInfo, UNITS, ALLERGENS }
    model ++> pages.import { DraftItem, Draft, IngredientInfo, RecipeSummary, UNITS, ALLERGENS }
    model ++> ui.subs { SubstituteAnswer }
    assist ++> pages.import { import_recipe, save_draft }
    assist ++> ui.subs { suggest_substitutes }
    kitchen ++> pages.import { list_ingredients, list_recipes }

    kitchen ++> pages.ingredients { list_ingredients, save_ingredient, delete_ingredient }
    kitchen ++> pages.index { list_ingredients, list_recipes }
    kitchen ++> pages.recipes { list_recipes, save_recipe }
    kitchen ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        save_recipe,
        delete_recipe,
        add_use,
        remove_use,
    }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { RecipeDetail, IngredientInfo, RecipeSummary, UseLine }
    model ++> ui.dish { UseLine, AllergenSource, AllergenInfo, UsedIn }

    ui.kit ++> pages.ingredients { Spinner, ErrorBox, Empty, unit_price }
    ui.kit ++> pages.index { ErrorBox, money }
    ui.kit ++> pages.recipes { Spinner, ErrorBox, Empty, money }
    ui.kit ++> pages.recipe { Spinner, ErrorBox, money }
    ui.kit ++> ui.dish { Empty, money, qty }
    ui.dish ++> pages.recipe { UsesTable, AllergenPanel, UsedInPanel }
    ui.auth ++> pages.layout { AuthCard }
    ui.kit ++> pages.week { Spinner, ErrorBox, money, qty }
    ui.kit ++> pages.shopping { Spinner, ErrorBox, Empty, money, amount_text }
    model ++> planner { PlanEntry, WeekPlan, ShoppingLine, ShoppingList }
    model ++> pages.week { WeekPlan, PlanEntry, RecipeSummary, DAYS }
    model ++> pages.shopping { ShoppingList }
    kitchen ++> planner {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        find_recipe,
        serving_cost,
    }
    include kitchen ++> planner { use_ingredient, use_recipe }
    planner ++> pages.week { get_week, plan_meal, unplan_meal, clear_week }
    planner ++> pages.shopping { shopping_list }
    planner ++> pages.index { get_week }
    kitchen ++> pages.week { list_recipes }
    ui.subs ++> pages.recipe { SubstitutePanel }
    ui.kit ++> ui.subs { Spinner, ErrorBox }
    ui.kit ++> pages.import { Spinner, ErrorBox, Empty, qty }
}
