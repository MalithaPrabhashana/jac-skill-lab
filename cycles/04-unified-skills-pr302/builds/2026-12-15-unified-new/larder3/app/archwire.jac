graph layers {
    model | kitchen | svc | web;

    """The site's pages, one per route, and the layout around them."""
    layer screens { pages.*; }

    """Pieces the pages are drawn with."""
    layer parts { ui.*; }
}

graph spaces {
    space api: native { kitchen | svc; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Parts: parts --> screens;
    edge Model: model --> screens;
    edge Svc: svc --> screens;

    model ++> kitchen {
        ALLERGENS,
        UNITS,
        IngredientInfo,
        RecipeSummary,
        UseLine,
        AllergenSource,
        UsedInEntry,
        RecipeDetail,
    }
    model ++> svc { IngredientInfo, RecipeSummary, RecipeDetail }
    model ++> pages.index { ALLERGENS, UNITS, IngredientInfo }
    kitchen ++> svc {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Plans,
        clean_allergens,
        ingredient_problem,
        my_ingredients,
        my_ingredient,
        ingredient_named,
        ingredient_info,
        ingredient_of,
        recipe_of,
        recipe_problem,
        my_recipes,
        my_recipe,
        recipe_named,
        loop_path,
        recipe_summary,
        recipe_detail,
    }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { AllergenSource, IngredientInfo, RecipeSummary, RecipeDetail }
    svc ++> pages.index { list_ingredients, save_ingredient, delete_ingredient }
    svc ++> pages.recipes { list_recipes, create_recipe }
    svc ++> pages.recipe {
        get_recipe,
        list_ingredients,
        list_recipes,
        update_recipe,
        delete_recipe,
        add_use,
        update_use,
        remove_use,
    }
    ui.kit ++> pages.index { Loading, ErrorNote, AllergenChips, unit_price }
    ui.kit ++> pages.recipes { Loading, ErrorNote, AllergenChips, money }
    ui.kit ++> pages.recipe { Loading, ErrorNote, money, amount }
}
