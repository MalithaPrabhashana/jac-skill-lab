graph layers {
    """What the kitchen keeps and works out on the server, and the shapes it shares with the pages."""
    layer kitchen { model | store | larder | recipes | ai | plan; }

    """What the browser shows: the pages, and the pieces they are built from."""
    layer screens { pages.* | ui.*; }

    web;
}

graph spaces {
    space api: native { store | larder | recipes | ai | plan; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
}

graph import {
    edge Serves: kitchen --> screens;

    store ++> larder { Ingredient, UsesIngredient, ALLERGENS, UNITS }
    store ++> recipes { Ingredient, Recipe, UsesIngredient, UsesRecipe, ALLERGENS }
    model ++> larder { IngredientView }
    model ++> recipes {
        RecipeSummary,
        UseView,
        AllergenSource,
        AllergenInfo,
        UsedInView,
        RecipeDetail,
        UseOption,
    }
    larder ++> recipes { find_ingredient, my_ingredients }
    model ++> pages.larder { IngredientView }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { RecipeDetail, UseOption, UsedInView, AllergenInfo }
    larder ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    larder ++> pages.index { list_ingredients }
    recipes ++> pages.index { list_recipes }
    recipes ++> pages.recipes { list_recipes, create_recipe }
    recipes ++> pages.recipe {
        get_recipe,
        use_options,
        add_use,
        set_use_qty,
        remove_use,
        update_recipe,
        delete_recipe,
    }
    ui.kit ++> pages.larder { Loading, ErrorNote, AllergenTags, AllergenPicker, unit_price }
    ui.kit ++> pages.index { Loading, ErrorNote, money }
    ui.kit ++> pages.recipes { Loading, ErrorNote, AllergenTags, money }
    ui.kit ++> pages.recipe { Loading, ErrorNote, AllergenTags, money, qty }

    store ++> ai { UNITS, ALLERGENS }
    model ++> ai { DraftItem, Draft, ImportOutcome, RecipeSummary, Substitute, SubOutcome }
    larder ++> ai {
        my_ingredients,
        ingredient_named,
        find_ingredient,
        make_ingredient,
        check_ingredient,
        clean_allergens,
    }
    recipes ++> ai {
        my_recipes,
        recipe_named,
        find_recipe,
        must_find,
        make_recipe,
        check_recipe,
        clean_steps,
        serving_cost,
        allergens_of,
        allergen_ingredients,
        connect_use,
        recipe_summary,
    }
    model ++> pages.import { DraftItem, Draft }
    ai ++> pages.import { read_pasted, save_draft }
    ui.kit ++> pages.import { Loading, ErrorNote, AllergenPicker, AllergenTags, unit_price, qty }
    model ++> ui.subs { SubOutcome }
    ai ++> ui.subs { suggest_substitutes }
    ui.kit ++> ui.subs { Loading, ErrorNote }
    ui.subs ++> pages.recipe { Substitutes }

    store ++> plan { Recipe, PlanEntry, Planned, UsesIngredient, UsesRecipe, DAYS }
    model ++> plan { PlanEntryView, ShoppingLine, ShoppingList }
    larder ++> plan { my_ingredients }
    recipes ++> plan { find_recipe, serving_cost, allergens_of }
    plan ++> pages.index { get_plan }
    model ++> pages.plan { PlanEntryView, RecipeSummary }
    plan ++> pages.plan { get_plan, add_to_plan, set_plan_servings, remove_from_plan, clear_plan }
    recipes ++> pages.plan { list_recipes }
    ui.kit ++> pages.plan { Loading, ErrorNote, money }
    model ++> pages.shopping { ShoppingList }
    plan ++> pages.shopping { shopping_list }
    ui.kit ++> pages.shopping { Loading, ErrorNote, money, qty }

    include larder ++> recipes | plan { make_ingredient }
    include recipes ++> plan { make_recipe, connect_use }
}
