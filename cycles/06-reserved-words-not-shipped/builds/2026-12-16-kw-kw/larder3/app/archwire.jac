graph layers {
    model;

    """What the server keeps and answers: the larder's graph, the endpoints over it, and the AI cook."""
    layer server { pantry | svc | chef; }

    """What the browser shows: the entry, the frame and the pages."""
    layer site { web | pages.*; }
}

graph spaces {
    space api: native { pantry | svc | chef; }
    space site: browser { entry web; pages.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | site;
    edge Calls: server --> site;

    model ++> pantry { ALLERGENS, UNITS }
    model ++> svc {
        IngredientInfo,
        RecipeCard,
        UseLine,
        AllergenSource,
        UsedInLine,
        RecipeDetail,
        PlanEntry,
        ShoppingLine,
        ShoppingList,
    }
    model ++> pages.larder { IngredientInfo, ALLERGENS, UNITS }
    model ++> chef { ALLERGENS, DraftItem, RecipeDraft, Substitute }
    model ++> pages.index { RecipeCard, RecipeDetail }
    model ++> pages.recipe { RecipeDetail, RecipeCard, IngredientInfo, UseLine, Substitute }
    model ++> pages.import { RecipeDraft, DraftItem, ALLERGENS, UNITS }
    chef ++> pages.recipe { suggest_substitutes }
    chef ++> pages.import { draft_from_text, save_draft }
    model ++> pages.plan { PlanEntry, RecipeCard, DAYS }
    model ++> pages.shopping { ShoppingList }
    svc ++> pages.plan {
        get_plan,
        list_recipes,
        plan_recipe,
        set_planned_servings,
        unplan,
        clear_plan,
    }
    svc ++> pages.shopping { shopping_list }
    pantry ++> svc {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        ingredients,
        find_ingredient,
        check_ingredient,
        ordered_allergens,
        recipes,
        find_recipe,
        check_recipe,
        clean_steps,
        check_qty,
        loop_if_used,
        ingredient_qty,
        recipe_qty,
        total_cost,
        serving_cost,
        allergen_paths,
        allergens_of,
        users_of,
        Planned,
        week,
        expand,
    }
    svc ++> pages.larder { list_ingredients, add_ingredient, update_ingredient, delete_ingredient }
    svc ++> pages.index { list_recipes, create_recipe }
    pantry ++> chef {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        ingredients,
        recipes,
        find_ingredient,
        find_recipe,
        ingredient_named,
        check_ingredient,
        check_recipe,
        check_qty,
        clean_steps,
        ordered_allergens,
        allergen_paths,
    }
    svc ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        add_use,
        remove_use,
        update_recipe,
        delete_recipe,
    }
}
