graph layers {
    model;

    """The server: each cook's graph of ingredients and recipes, and the endpoints over it."""
    layer kitchens { kitchen | larder | cookbook | assist | week; }

    """The pages and the parts they are drawn with."""
    layer screens { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { kitchen | larder | cookbook | assist | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Model: model --> kitchens | screens;
    edge Kitchens: kitchens --> screens;

    model ++> kitchen { ALLERGENS }
    model ++> larder { UNITS, IngredientView }
    kitchen ++> larder {
        Ingredient,
        UsesIngredient,
        my_ingredients,
        find_ingredient,
        clean_name,
        clean_allergens,
    }
    model ++> cookbook { ALLERGENS, UseView, AllergenView, RecipeLink, RecipeSummary, RecipeDetail }
    kitchen ++> cookbook {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Cooks,
        my_recipes,
        find_recipe,
        find_ingredient,
        clean_name,
    }
    cookbook ++> pages.recipes { list_recipes, create_recipe }
    cookbook ++> pages.recipe {
        list_recipes,
        recipe_detail,
        update_recipe,
        delete_recipe,
        set_use,
        remove_use,
    }
    larder ++> pages.recipe { list_ingredients }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { IngredientView, RecipeSummary, RecipeDetail, UseView }
    ui.kit ++> pages.recipes { Spinner, ErrorBox, AllergenTags, money, plural }
    ui.kit ++> pages.recipe { Spinner, ErrorBox, AllergenTags, money, plural, qty_text }
    larder ++> pages.index { list_ingredients }
    larder ++> pages.larder {
        list_ingredients,
        create_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    model ++> pages.index { IngredientView }
    model ++> pages.larder { UNITS, IngredientView }
    model ++> ui.kit { ALLERGENS }
    ui.kit ++> pages.layout { Spinner }
    ui.kit ++> pages.login { ErrorBox }
    ui.kit ++> pages.index { Spinner, ErrorBox, plural }
    ui.kit ++> pages.larder { Spinner, ErrorBox, AllergenTags, AllergenPicker, unit_price, plural }
    ui.theme ++> pages.layout { ThemeToggle }
    model ++> assist { ALLERGENS, UNITS, DraftItem, Draft, Suggestion, Suggestions, RecipeSummary }
    kitchen ++> assist { Ingredient, UsesIngredient, my_ingredients, find_ingredient, find_recipe }
    larder ++> assist { ingredient_named, add_ingredient }
    cookbook ++> assist { add_recipe, use_ingredient, summary, chains }
    assist ++> pages.import { read_pasted, save_draft }
    larder ++> pages.import { list_ingredients }
    model ++> pages.import { UNITS, IngredientView, DraftItem, Draft, RecipeSummary }
    ui.kit ++> pages.import { Spinner, ErrorBox, AllergenPicker, AllergenTags, qty_text }
    assist ++> ui.swaps { suggest_substitutes }
    model ++> ui.swaps { Suggestions }
    ui.kit ++> ui.swaps { Spinner, ErrorBox }
    ui.swaps ++> pages.recipe { Substitutes }
    model ++> week { DAYS, PlanEntry, ShoppingLine, ShoppingList }
    kitchen ++> week {
        Ingredient,
        Recipe,
        PlanItem,
        Cooks,
        UsesIngredient,
        UsesRecipe,
        find_recipe,
    }
    cookbook ++> week { total_cost }
    week ++> pages.plan {
        list_plan,
        add_to_plan,
        change_plan_servings,
        remove_from_plan,
        clear_plan,
    }
    cookbook ++> pages.plan { list_recipes }
    model ++> pages.plan { DAYS, PlanEntry, RecipeSummary }
    ui.kit ++> pages.plan { Spinner, ErrorBox, money, qty_text }
    week ++> pages.shopping { shopping_list }
    model ++> pages.shopping { ShoppingList }
    ui.kit ++> pages.shopping { Spinner, ErrorBox, money, qty_text, plural }
}
