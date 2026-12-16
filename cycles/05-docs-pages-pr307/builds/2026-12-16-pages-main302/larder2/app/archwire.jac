graph layers {
    model;

    """The server: each user's larder, recipes, AI helpers and week plan, kept in their own graph."""
    layer server { svc.*; }

    """The site: the pages a cook uses, the parts they are drawn with, and the entry that styles them."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | site;
    edge Api: server --> site;

    model ++> svc.larder { IngredientView, ALLERGENS, UNITS }
    model ++> pages.index { IngredientView, ALLERGENS, UNITS }
    model ++> svc.cook { AllergenPath, AllergenView, UsedInView, ALLERGENS }
    model ++> svc.recipes { RecipeSummary, RecipeDetail, UseView, ALLERGENS }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe {
        RecipeDetail,
        UseView,
        IngredientView,
        RecipeSummary,
        AllergenView,
        Substitute,
        SubstituteReply,
    }
    svc.graph ++> svc.larder { Ingredient, my_ingredient, clean_name }
    svc.cook ++> svc.larder { recipes_using }
    svc.graph ++> svc.cook {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        IngredientUse,
        RecipeUse,
        Need,
    }
    svc.graph ++> svc.recipes {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        my_ingredient,
        my_recipe,
        clean_name,
        is_ingredient,
        is_recipe,
    }
    svc.cook ++> svc.recipes {
        ingredient_uses,
        recipe_uses,
        batch_cost,
        serving_cost,
        deep_allergens,
        allergen_paths,
        loop_through,
        users_of,
    }
    svc.recipes ++> pages.recipes { list_recipes, create_recipe }
    svc.recipes ++> pages.recipe {
        get_recipe,
        update_recipe,
        delete_recipe,
        add_use,
        change_use,
        remove_use,
        list_recipes,
    }
    svc.larder ++> pages.recipe | pages.import { list_ingredients }
    model ++> svc.ai {
        DraftItem,
        RecipeDraft,
        DraftReply,
        Substitute,
        SubstituteReply,
        ALLERGENS,
        UNITS,
    }
    model ++> pages.import { DraftItem, RecipeDraft, DraftReply, IngredientView, ALLERGENS, UNITS }
    svc.graph ++> svc.ai {
        Ingredient,
        Recipe,
        UsesIngredient,
        my_ingredient,
        my_recipe,
        clean_name,
    }
    svc.cook ++> svc.ai { allergen_paths }
    model ++> svc.plan { PlanEntry, PlanDay, ShoppingLine, ShoppingList, DAYS, ALLERGENS }
    model ++> pages.plan { PlanEntry, PlanDay, RecipeSummary }
    model ++> pages.shopping { ShoppingList }
    svc.graph ++> svc.plan { Day, Planned, PlannedUse, Need, my_recipe, day_node, planned_uses }
    svc.cook ++> svc.plan { serving_cost, deep_allergens, expand_into }
    svc.plan ++> pages.plan { get_plan, plan_recipe, change_planned, unplan, clear_plan }
    svc.plan ++> pages.shopping { shopping_list }
    svc.recipes ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan | pages.shopping { Spinner, ErrorBox }
    ui.fmt ++> pages.plan { money, amount }
    ui.fmt ++> pages.shopping { money, quantity }
    svc.llm ++> svc.ai { KnownIngredient, read_recipe, suggest }
    svc.ai ++> pages.import { read_pasted_recipe, save_draft }
    svc.ai ++> pages.recipe { suggest_substitutes }
    ui.kit ++> pages.import { Spinner, ErrorBox }
    ui.fmt ++> pages.import { amount, bulk, bulk_label }
    svc.larder ++> pages.index {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    ui.kit ++> pages.index | pages.recipes | pages.recipe { Spinner, ErrorBox }
    ui.kit ++> pages.login { ErrorBox }
    ui.kit ++> pages.layout { Spinner }
    ui.theme ++> pages.layout { ThemeToggle }
    ui.fmt ++> pages.index { amount, bulk, bulk_label, price_label }
    ui.fmt ++> pages.recipes { money }
    ui.fmt ++> pages.recipe { money, amount }
}
