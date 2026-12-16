graph layers {
    model;

    """The server: the kitchen's graph and the endpoints each signed-in cook calls."""
    layer server { kitchen | larder | recipes | assistant | planner; }

    """The site: its entry, its pages and the parts they share."""
    layer site {
        web
            | ui.kit
            | pages.layout
            | pages.login
            | pages.index
            | pages.larder
            | pages.recipe
            | pages.paste
            | pages.plan
            | pages.shopping;
    }
}

graph spaces {
    space api: native { kitchen | larder | recipes | assistant | planner; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    """The shared types reach both the server and the pages."""
    edge Model: model --> server | site;
    """Pages call the server's endpoints; the server never reads the site."""
    edge Server: server --> site;

    model ++> kitchen { RecipeRef, AllergenSource }
    kitchen ++> larder {
        Ingredient,
        UsesIngredient,
        UNITS,
        clean_name,
        clean_allergens,
        find_ingredient,
        ingredient_named,
    }
    kitchen ++> recipes {
        Recipe,
        UsesIngredient,
        UsesRecipe,
        ALLERGENS,
        clean_name,
        find_ingredient,
        find_recipe,
        recipe_named,
        path_between,
        users_of,
        batch_cost,
        unpriced_in,
        Cooks,
        allergen_sources,
    }
    model ++> larder { Outcome, IngredientInfo }
    model ++> recipes { Outcome, RecipeSummary, RecipeDetail, UseLine, AllergenSource }
    model ++> pages.larder { Outcome, IngredientInfo }
    model ++> pages.index { Outcome, RecipeSummary }
    model ++> pages.recipe { Outcome, RecipeDetail, UseLine, IngredientInfo, RecipeSummary }
    larder ++> pages.larder { list_ingredients, save_ingredient, delete_ingredient }
    larder ++> pages.recipe { list_ingredients }
    recipes ++> pages.index { list_recipes, save_recipe }
    recipes ++> pages.recipe {
        get_recipe,
        list_recipes,
        save_recipe,
        delete_recipe,
        add_use,
        remove_use,
    }
    ui.kit ++> pages.larder { Spinner, ErrorBox, Notice, AllergenTags, money }
    ui.kit ++> pages.index { Spinner, ErrorBox, AllergenTags, money }
    ui.kit ++> pages.recipe { Spinner, ErrorBox, Notice, AllergenTags, money, qty_text }
    kitchen ++> assistant {
        Ingredient,
        Recipe,
        UsesIngredient,
        UNITS,
        ALLERGENS,
        clean_name,
        clean_allergens,
        find_ingredient,
        ingredient_named,
        find_recipe,
        recipe_named,
        allergen_sources,
        add_amounts,
    }
    model ++> assistant { Outcome, DraftItem, DraftRecipe, DraftReply, Substitute, SubstituteReply }
    model ++> pages.paste { Outcome, DraftItem, DraftRecipe, DraftReply, IngredientInfo }
    model ++> pages.recipe { SubstituteReply }
    assistant ++> pages.paste { read_pasted, save_draft }
    assistant ++> pages.recipe { suggest_substitutes }
    larder ++> pages.paste { list_ingredients }
    ui.kit ++> pages.paste { Spinner, ErrorBox, AllergenTags, qty_text }
    kitchen ++> planner {
        Day,
        PlanItem,
        Holds,
        Cooks,
        Ingredient,
        DAYS,
        find_recipe,
        batch_cost,
        add_amounts,
    }
    model ++> planner { Outcome, PlanEntry, PlanDay, ShoppingLine, ShoppingList }
    model ++> pages.plan { Outcome, PlanDay, PlanEntry, RecipeSummary }
    model ++> pages.shopping { ShoppingList }
    planner ++> pages.plan { get_plan, plan_recipe, change_servings, unplan, clear_plan }
    recipes ++> pages.plan { list_recipes }
    planner ++> pages.shopping { shopping_list }
    ui.kit ++> pages.plan { Spinner, ErrorBox, Notice, money, qty_text }
    ui.kit ++> pages.shopping { Spinner, ErrorBox, money, qty_text }
}
