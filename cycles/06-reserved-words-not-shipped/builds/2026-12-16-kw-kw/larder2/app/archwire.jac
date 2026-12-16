graph layers {
    model;

    """The server: each cook's graph of ingredients and recipes, and the endpoints that read and change it."""
    layer backend { kitchen | chef | api; }

    """The pages a cook sees, and the pieces they are drawn with."""
    layer frontend { web | ui.kit | pages.*; }
}

graph spaces {
    space server: native { api | kitchen | chef; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run server; serve site; }
}

graph import {
    edge Shared: model --> backend | frontend;
    edge Calls: backend --> frontend;

    model ++> kitchen {
        ALLERGENS,
        UNITS,
        IngredientInfo,
        RecipeCard,
        UseLine,
        AllergenTrail,
        RecipeLink,
        RecipeDetail,
        PlanEntry,
        ShopLine,
        ShoppingList,
    }
    model ++> api {
        Outcome,
        IngredientInfo,
        RecipeCard,
        RecipeDetail,
        amount,
        ALLERGENS,
        Draft,
        DraftResult,
        SwapResult,
        DAYS,
        PlanEntry,
        ShoppingList,
    }
    model ++> chef { IngredientInfo, RecipeCard, Draft, DraftItem, Swap, UNITS }
    kitchen ++> chef { tidy, same_name, sorted_allergens, clean_steps }
    chef ++> api { KnownIngredient, read_recipe, suggest_swaps, to_draft, culprits_of }
    model ++> pages.larder { IngredientInfo, ALLERGENS, UNITS, amount, unit_price, bulk_price }
    kitchen ++> api {
        Ingredient,
        tidy,
        same_name,
        ingredient_problem,
        sorted_allergens,
        ingredient_info,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        recipe_problem,
        clean_steps,
        loop_path,
        ingredient_uses,
        recipe_uses,
        ingredient_of,
        recipe_of,
        recipe_card,
        recipe_detail,
        allergen_paths,
        Week,
        Planned,
        planned_of,
        plan_entry,
        shop,
    }
    api ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    api ++> pages.index { list_recipes, create_recipe }
    api ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        update_recipe,
        delete_recipe,
        add_use,
        change_use,
        remove_use,
        suggest_substitutes,
    }
    model ++> pages.index { RecipeCard, money }
    model ++> pages.recipe {
        RecipeDetail,
        IngredientInfo,
        RecipeCard,
        UseLine,
        Swap,
        money,
        amount,
    }
    ui.kit ++> pages.index { Loading, Notice, AllergenChips, error_text }
    ui.kit ++> pages.recipe { Loading, Notice, AllergenChips, error_text }
    api ++> pages.import { parse_recipe, save_draft }
    api ++> pages.plan { get_plan, list_recipes, plan_recipe, change_planned, unplan, clear_plan }
    api ++> pages.shopping { shopping_list }
    model ++> pages.plan { PlanEntry, RecipeCard, DAYS, money, amount }
    model ++> pages.shopping { ShoppingList, money, measure }
    ui.kit ++> pages.plan { Loading, Notice, error_text }
    ui.kit ++> pages.shopping { Loading, Notice, error_text }
    model ++> pages.import { Draft, DraftItem, ALLERGENS, UNITS, amount }
    ui.kit ++> pages.import { Loading, Notice, AllergenChips, error_text }
    ui.kit ++> pages.larder { Loading, Notice, AllergenChips, error_text }
    ui.kit ++> pages.layout { Loading, saved_theme, show_theme }
    ui.kit ++> pages.login { Notice }
}
