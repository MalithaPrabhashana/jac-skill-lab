graph layers {
    model;

    """The server: the larder, the recipes, the plan and the AI that helps with them."""
    layer server { larder | chef; }

    """What the browser shows: the entry, the pages and the components they share."""
    layer screens { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { larder | chef; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | screens;
    edge Calls: server --> screens;

    model ++> larder {
        UNITS,
        ALLERGENS,
        IngredientView,
        RecipeSummary,
        UseView,
        AllergenView,
        UsedInView,
        RecipeDetail,
        RecipeDraft,
        DAYS,
        PlanView,
        ShopItem,
        ShoppingList,
    }
    model ++> chef { UNITS, ALLERGENS, DraftItem, RecipeDraft, Suggestion, SubstituteResult }
    larder ++> chef {
        Ingredient,
        UsesRecipe,
        clean_name,
        clean_steps,
        find_recipe,
        collect_paths,
        expand,
    }
    model ++> pages.larder { UNITS, ALLERGENS, IngredientView }
    larder ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    ui.kit ++> pages.larder { Spinner, ErrorBox, Notice, unit_price }
    ui.kit ++> pages.layout { Spinner, ThemeSwitch }
    ui.kit ++> pages.login { ErrorBox }
    model ++> pages.index { RecipeSummary }
    larder ++> pages.index { list_recipes, create_recipe }
    ui.kit ++> pages.index { Spinner, ErrorBox, money }
    model ++> pages.recipe {
        IngredientView,
        RecipeSummary,
        RecipeDetail,
        UseView,
        SubstituteResult,
    }
    chef ++> pages.recipe { ai_substitutes }
    larder ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        update_recipe,
        set_use,
        remove_use,
        delete_recipe,
    }
    ui.kit ++> pages.recipe { Spinner, ErrorBox, money, qty_text }
    model ++> pages.paste {
        UNITS,
        ALLERGENS,
        IngredientView,
        RecipeSummary,
        DraftItem,
        RecipeDraft,
    }
    larder ++> pages.paste { list_ingredients, save_draft }
    chef ++> pages.paste { ai_read_recipe }
    ui.kit ++> pages.paste { Spinner, ErrorBox, qty_text }
    model ++> pages.plan { DAYS, PlanView, RecipeSummary, ShoppingList }
    larder ++> pages.plan {
        get_plan,
        list_recipes,
        add_to_plan,
        set_plan_servings,
        remove_from_plan,
        clear_plan,
        shopping_list,
    }
    ui.kit ++> pages.plan { Spinner, ErrorBox, money, qty_text }
}
