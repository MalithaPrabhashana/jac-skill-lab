graph layers {
    """What the server keeps and answers: the cook's graph and the endpoints over it."""
    layer server { kitchen | api | chef; }

    """What the browser shows: the entry, the pages and the pieces they share."""
    layer site { web | ui.* | pages.*; }

    model;
}

graph spaces {
    space api: native { kitchen | api | chef; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Model: model --> server | site;
    edge Calls: server --> site;

    model ++> kitchen {
        ShoppingItem,
        ShoppingList,
        ALLERGENS,
        IngredientView,
        UseView,
        AllergenPath,
        AllergenView,
        UsedInView,
        RecipeSummary,
        RecipeDetail,
    }
    model ++> api {
        DAYS,
        PlanEntryView,
        DayView,
        WeekView,
        ShoppingList,
        UNITS,
        ALLERGENS,
        IngredientView,
        RecipeSummary,
        RecipeDetail,
        Choice,
        Draft,
        DraftItem,
        DraftReply,
        SubstituteView,
        SubstituteReply,
    }
    chef ++> api { read_recipe, suggest_substitutes_for }
    model ++> pages.larder { UNITS, ALLERGENS, IngredientView, money }
    kitchen ++> api {
        Day,
        Plans,
        serving_cost,
        shopping_for,
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        allergens_of,
        clean_allergens,
        ingredient_view,
        loop_through,
        recipe_detail,
        recipe_summary,
    }
    model ++> pages.recipes { RecipeSummary, money }
    model ++> pages.recipe { RecipeDetail, Choice, UseView, money, amount }
    api ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    api ++> pages.recipes { list_recipes, create_recipe }
    api ++> pages.import { draft_recipe, save_draft }
    api ++> ui.substitutes { suggest_substitutes }
    model ++> pages.import { UNITS, ALLERGENS, Draft, DraftItem, DraftReply, money }
    model ++> ui.substitutes { SubstituteReply }
    ui.substitutes ++> pages.recipe { Substitutes }
    api ++> pages.plan {
        get_week,
        list_recipes,
        plan_recipe,
        unplan_recipe,
        clear_week,
        shopping_list,
    }
    model ++> pages.plan {
        DAYS,
        WeekView,
        PlanEntryView,
        RecipeSummary,
        ShoppingList,
        money,
        amount,
    }
    api ++> pages.recipe {
        get_recipe,
        recipe_choices,
        set_use,
        remove_use,
        update_recipe,
        delete_recipe,
    }
    ui.status ++> pages.larder { Loading, ErrorBox, Done }
    ui.status ++> pages.recipes | pages.recipe | pages.import | pages.plan | ui.substitutes {
        Loading,
        ErrorBox,
    }
    ui.status ++> pages.layout { Loading }
    ui.theme ++> pages.layout { ThemeToggle }
    ui.auth ++> pages.layout { AuthScreen }
}
