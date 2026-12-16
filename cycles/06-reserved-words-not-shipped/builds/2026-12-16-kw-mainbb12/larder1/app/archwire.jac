graph layers {
    model;

    """The server: the larder's graph, what it works out, and the endpoints pages call."""
    layer server { kitchen | chef | svc; }

    """The site: its entry, shared parts and pages."""
    layer site { web | ui | pages.*; }
}

graph spaces {
    space api: native { kitchen | chef | svc; }
    space site: browser { entry web; ui | pages.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Views: model --> server | site;
    edge Calls: server --> site;

    model ++> kitchen {
        IngredientView,
        ALLERGENS,
        DAYS,
        UseView,
        AllergenInfo,
        AllergenSource,
        RecipeRef,
        RecipeSummary,
        RecipeDetail,
        PlanItem,
        ShoppingLine,
        ShoppingList,
    }
    model ++> chef { DraftItem, RecipeDraft, Substitute, ALLERGENS, UNITS }
    model ++> svc {
        IngredientView,
        UNITS,
        DAYS,
        RecipeSummary,
        RecipeDetail,
        RecipeDraft,
        Substitute,
        PlanItem,
        ShoppingList,
    }
    kitchen ++> chef { Ingredient, Recipe, allergen_info, recipe_detail }
    kitchen ++> svc {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        PlanEntry,
        Planned,
        ingredient_view,
        my_ingredient,
        my_recipe,
        my_plan_entry,
        clean_allergens,
        loop_if_used,
        recipe_summary,
        recipe_detail,
        plan_items,
        shopping,
    }
    chef ++> svc { read_draft, swaps_for }

    svc ++> pages.index { list_ingredients, add_ingredient, update_ingredient, delete_ingredient }
    svc ++> pages.recipes { list_recipes, create_recipe }
    svc ++> pages.recipe {
        get_recipe,
        update_recipe,
        delete_recipe,
        add_use,
        remove_use,
        list_ingredients,
        list_recipes,
        suggest_substitutes,
    }
    svc ++> pages.paste { draft_from_text, save_draft }
    svc ++> pages.plan {
        list_plan,
        plan_recipe,
        set_plan_servings,
        unplan,
        clear_plan,
        list_recipes,
    }
    svc ++> pages.shopping { shopping_list }

    model ++> pages.index { IngredientView, ALLERGENS, UNITS }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe {
        RecipeDetail,
        UseView,
        AllergenInfo,
        IngredientView,
        RecipeSummary,
        Substitute,
    }
    model ++> pages.paste { RecipeDraft, DraftItem, ALLERGENS, UNITS }
    model ++> pages.plan { PlanItem, RecipeSummary, DAYS }
    model ++> pages.shopping { ShoppingList }

    ui ++> pages.layout { LoginForm, Spinner }
    ui ++> pages.index { ErrorNote, Spinner, unit_money }
    ui ++> pages.recipes { ErrorNote, Spinner, money }
    ui ++> pages.recipe { ErrorNote, Spinner, money, qty_text }
    ui ++> pages.paste { ErrorNote, Spinner, qty_text }
    ui ++> pages.plan { ErrorNote, Spinner, money }
    ui ++> pages.shopping { ErrorNote, Spinner, money, qty_text }
}
