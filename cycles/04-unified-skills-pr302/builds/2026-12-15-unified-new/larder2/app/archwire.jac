graph layers {
    model;

    """The server: each cook's graph of ingredients and recipes, and the endpoints over it."""
    layer server { kitchen | api | chef | week; }

    """The browser's shell: the style sheet, and the parts every page shares."""
    layer shell { web | ui.kit; }

    """The site's pages, one for each address."""
    layer screens { pages.*; }
}

graph spaces {
    space api: native { kitchen | api | chef | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Shapes: model --> server | shell | screens;
    edge Calls: server --> screens;
    edge Parts: shell --> screens;

    model ++> kitchen {
        Outcome,
        IngredientInfo,
        ALLERGENS,
        UNITS,
        RecipeInfo,
        RecipeDetail,
        RecipeRef,
        UseLine,
        AllergenInfo,
        AllergenSource,
        ShoppingList,
        ShopItem,
    }
    model ++> api { Outcome, IngredientInfo, RecipeInfo, RecipeDetail, amount }
    model ++> pages.larder { IngredientInfo, Outcome, ALLERGENS, UNITS, money }
    model ++> pages.recipes { RecipeInfo, Outcome, money }
    model ++> pages.recipe {
        RecipeDetail,
        IngredientInfo,
        RecipeInfo,
        UseLine,
        Outcome,
        SwapResult,
        money,
        amount,
    }
    model ++> ui.kit { ALLERGENS }
    model ++> week { Outcome, PlanItem, ShoppingList, DAYS, amount }
    model ++> pages.plan { PlanItem, RecipeInfo, Outcome, DAYS, money, amount }
    model ++> pages.shopping { ShoppingList, ShopItem, money, amount }
    kitchen ++> week {
        PlanEntry,
        Cooks,
        done,
        refused,
        find_recipe,
        my_plan,
        planned_recipe,
        find_entry,
        serving_cost,
        shop_for,
    }
    week ++> pages.plan { get_plan, plan_meal, change_meal, remove_meal, clear_week }
    week ++> pages.shopping { shopping_list }
    api ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan { Spinner, ErrorNote, Notice }
    ui.kit ++> pages.shopping { Spinner, ErrorNote }
    model ++> chef {
        Outcome,
        Draft,
        DraftItem,
        DraftResult,
        SwapIdea,
        SwapResult,
        ALLERGENS,
        UNITS,
    }
    kitchen ++> chef {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        done,
        refused,
        my_ingredients,
        my_recipes,
        find_ingredient,
        find_recipe,
        ingredient_called,
        recipe_called,
        ingredient_problem,
        clean_allergens,
        recipe_problem,
        clean_steps,
        ingredient_uses,
        recipe_uses,
        allergen_chains,
    }
    kitchen ++> api {
        Ingredient,
        Recipe,
        Cooks,
        UsesIngredient,
        UsesRecipe,
        done,
        refused,
        my_ingredients,
        my_recipes,
        find_ingredient,
        find_recipe,
        ingredient_problem,
        clean_allergens,
        ingredient_info,
        recipe_problem,
        clean_steps,
        ingredient_uses,
        recipe_uses,
        loop_through,
        recipe_info,
        recipe_detail_of,
    }
    api ++> pages.larder { list_ingredients, add_ingredient, update_ingredient, delete_ingredient }
    api ++> pages.recipes { list_recipes, create_recipe }
    api ++> pages.recipe {
        recipe_detail,
        list_ingredients,
        list_recipes,
        put_use,
        remove_use,
        update_recipe,
        delete_recipe,
    }
    ui.kit ++> pages.larder | pages.recipes { Spinner, ErrorNote, Notice, AllergenChips }
    ui.kit ++> pages.recipe { Spinner, ErrorNote }
    ui.kit ++> pages.paste { Spinner, ErrorNote, Notice }
    model ++> pages.paste {
        Draft,
        DraftItem,
        DraftResult,
        IngredientInfo,
        RecipeInfo,
        Outcome,
        ALLERGENS,
        UNITS,
        amount,
    }
    chef ++> pages.recipe { suggest_substitutes }
    chef ++> pages.paste { parse_recipe, save_draft }
    api ++> pages.paste { list_ingredients, list_recipes }
}
