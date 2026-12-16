graph layers {
    """The pages a cook sees, one module per route, and the layout around them."""
    layer screens { pages.*; }

    model | kitchen | pantry | cookbook | chef | planner | ui.kit | web;
}

graph spaces {
    space api: native { kitchen | pantry | cookbook | chef | planner; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> screens;
    edge Kit: ui.kit --> screens;
    edge Served: pantry | cookbook | chef | planner --> screens;

    model ++> kitchen {
        UNITS,
        ALLERGENS,
        IngredientInfo,
        RecipeCard,
        UseLine,
        AllergenSource,
        AllergenTrail,
        UsedIn,
        RecipeDetail,
        DAYS,
        PlanEntry,
        ShoppingLine,
        ShoppingList,
    }
    model ++> pantry { IngredientInfo, Saved }
    model ++> planner { DAYS, Saved, PlanEntry, ShoppingList }
    model ++> pages.plan { DAYS, Saved, PlanEntry, ShoppingList, RecipeCard }
    model ++> cookbook { Saved, RecipeCard, RecipeDetail }
    model ++> chef {
        UNITS,
        ALLERGENS,
        Saved,
        DraftItem,
        Draft,
        DraftReply,
        Substitute,
        SubstituteReply,
    }
    model ++> pages.larder { UNITS, ALLERGENS, IngredientInfo, Saved }
    model ++> pages.index { RecipeCard, Saved }
    model ++> pages.recipe {
        RecipeDetail,
        IngredientInfo,
        RecipeCard,
        Saved,
        UseLine,
        Substitute,
        SubstituteReply,
    }
    model ++> pages.paste { UNITS, ALLERGENS, Saved, DraftItem, Draft, DraftReply }
    kitchen ++> pantry {
        Ingredient,
        my_ingredients,
        find_ingredient,
        ingredient_named,
        ingredient_problem,
        clean_allergens,
        ingredient_info,
    }
    kitchen ++> cookbook {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        my_recipes,
        find_recipe,
        recipe_named,
        recipe_problem,
        clean_steps,
        find_ingredient,
        loop_if_used,
        recipe_card,
        recipe_detail,
        amount_text,
    }
    kitchen ++> chef {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        my_ingredients,
        my_recipes,
        find_ingredient,
        find_recipe,
        ingredient_named,
        recipe_named,
        ingredient_problem,
        recipe_problem,
        clean_allergens,
        clean_steps,
        allergen_trails,
    }
    pantry ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    pantry ++> pages.recipe { list_ingredients }
    cookbook ++> pages.index { list_recipes, create_recipe }
    cookbook ++> pages.recipe {
        open_recipe,
        list_recipes,
        update_recipe,
        delete_recipe,
        add_use,
        update_use,
        remove_use,
    }
    chef ++> pages.paste { read_pasted, save_draft }
    kitchen ++> planner { Planned, my_week, find_recipe, plan_entries, shopping_for, amount_text }
    planner ++> pages.plan { week_plan, plan_recipe, unplan, clear_week, shopping_list }
    cookbook ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan {
        Spinner,
        ErrorNote,
        Notice,
        Empty,
        Chips,
        money,
        unit_price,
        qty_text,
        parse_number,
    }
    chef ++> pages.recipe { suggest_substitutes }
    ui.kit ++> pages.larder { Spinner, ErrorNote, Notice, Empty, Chips, unit_price, parse_number }
    ui.kit ++> pages.index { Spinner, ErrorNote, Notice, Empty, Chips, money, parse_number }
    ui.kit ++> pages.recipe {
        Spinner,
        ErrorNote,
        Notice,
        Empty,
        Chips,
        money,
        qty_text,
        parse_number,
    }
    ui.kit ++> pages.paste { Spinner, ErrorNote, Notice, Chips, qty_text, unit_price, parse_number }
    ui.kit ++> pages.layout { Spinner }
    ui.kit ++> pages.login { Notice }
}
