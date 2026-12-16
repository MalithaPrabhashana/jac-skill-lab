graph layers {
    model;

    """The server: each cook's larder, recipes, AI drafts and week plan."""
    layer server { srv.*; }

    """The site: the pages a cook uses, and the pieces they share."""
    layer site { web | ui.* | pages.*; }
}

graph spaces {
    space api: native { srv.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | site;
    edge Calls: server --> site;

    model ++> srv.kitchen {
        ALLERGENS,
        UNITS,
        Outcome,
        IngredientView,
        RecipeSummary,
        UseView,
        AllergenSource,
        RecipeRef,
        RecipeDetail,
    }
    model ++> pages.index { ALLERGENS, UNITS, IngredientView }
    srv.kitchen ++> pages.index { list_ingredients, save_ingredient, delete_ingredient }
    ui.kit ++> pages.index { Notice, Spinner, AllergenTags, unit_price }
    ui.kit ++> pages.layout { Spinner }
    ui.auth ++> pages.layout { AuthPanel }
    model ++> pages.recipes { RecipeSummary }
    model ++> srv.assist {
        ALLERGENS,
        UNITS,
        Outcome,
        DraftItem,
        Draft,
        DraftReply,
        Suggestion,
        SuggestionReply,
    }
    srv.kitchen ++> srv.assist {
        Ingredient,
        own_recipe,
        own_ingredient,
        check_ingredient,
        allergen_trails,
        save_recipe,
        save_ingredient,
        add_use,
    }
    model ++> pages.recipe { RecipeDetail, IngredientView, RecipeSummary, SuggestionReply }
    srv.assist ++> pages.recipe { suggest_substitutes }
    model ++> pages.paste { ALLERGENS, UNITS, IngredientView, DraftItem, Draft }
    srv.assist ++> pages.paste { draft_from_text, save_draft }
    srv.kitchen ++> pages.paste { list_ingredients }
    model ++> srv.week { Outcome, SlotView, ShopLine, ShoppingList }
    srv.kitchen ++> srv.week { Recipe, Need, own_recipe, needs, cost_of }
    include srv.kitchen ++> srv.week { save_ingredient, save_recipe, add_use }
    model ++> pages.plan { DAYS, SlotView, RecipeSummary, ShoppingList }
    srv.week ++> pages.plan { week_plan, plan_meal, unplan, clear_week, shopping_list }
    srv.kitchen ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan { Notice, Spinner, money, amount }
    ui.kit ++> pages.paste { Notice, Spinner, AllergenTags, unit_price, amount }
    srv.kitchen ++> pages.recipes { list_recipes, save_recipe }
    srv.kitchen ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        add_use,
        remove_use,
        save_recipe,
        delete_recipe,
    }
    ui.kit ++> pages.recipes { Notice, Spinner, AllergenTags, money }
    ui.kit ++> pages.recipe { Notice, Spinner, AllergenTags, money, amount }
}
