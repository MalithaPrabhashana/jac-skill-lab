graph layers {
    model;

    """The server: each cook's larder and recipes, and the AI that reads recipes and suggests swaps."""
    layer server { kitchen | chef | week; }

    """The site: the pages a cook uses, the frame around them and the parts they share."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { kitchen | chef | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shapes: model --> server | site;
    edge Calls: server --> site;

    model ++> kitchen {
        IngredientView,
        UseView,
        AllergenSource,
        RecipeRef,
        RecipeSummary,
        RecipeDetail,
    }
    model ++> chef { Draft, DraftLine, Suggestion, RecipeDetail }
    kitchen ++> chef {
        ALLERGENS,
        Ingredient,
        refuse,
        clean_name,
        check_ingredient,
        ordered,
        my_ingredients,
        my_recipes,
        find_ingredient,
        find_recipe,
        carriers,
        detail,
        create_recipe,
        set_use,
    }
    model ++> week { MealView, ShoppingLine, ShoppingList }
    include kitchen ++> week { add_ingredient, create_recipe, set_use, delete_recipe }
    kitchen ++> week {
        Recipe,
        refuse,
        ordered,
        my_ingredients,
        find_recipe,
        per_serving,
        allergen_paths,
        expand,
    }
    model ++> pages.larder { IngredientView }
    model ++> pages.plan { MealView, RecipeSummary }
    model ++> pages.shopping { ShoppingList, ShoppingLine }
    week ++> pages.plan { get_plan, add_meal, update_meal, remove_meal, clear_plan }
    week ++> pages.index { get_plan }
    week ++> pages.shopping { shopping_list, mark_got }
    kitchen ++> pages.plan { list_recipes }
    model ++> pages.recipes { RecipeSummary }
    model ++> pages.recipe { IngredientView, RecipeSummary, RecipeDetail, UseView, Suggestion }
    model ++> pages.import { Draft, DraftLine }
    kitchen ++> pages.larder {
        list_ingredients,
        add_ingredient,
        update_ingredient,
        delete_ingredient,
    }
    kitchen ++> pages.index { list_ingredients, list_recipes }
    kitchen ++> pages.recipes { list_recipes, create_recipe }
    kitchen ++> pages.recipe {
        get_recipe,
        update_recipe,
        delete_recipe,
        set_use,
        remove_use,
        list_ingredients,
        list_recipes,
    }
    chef ++> pages.recipe { suggest_substitutes }
    chef ++> pages.import { parse_recipe, save_draft }
    ui.kit ++> pages.larder {
        ALLERGEN_NAMES,
        UNIT_NAMES,
        unit_price,
        problem,
        Spinner,
        ErrorBox,
        Chips,
    }
    ui.kit ++> pages.index { money, problem, ErrorBox }
    ui.kit ++> pages.recipes { money, problem, Spinner, ErrorBox, Chips }
    ui.kit ++> pages.recipe { money, qty_text, problem, Spinner, ErrorBox, Chips }
    ui.kit ++> pages.import {
        ALLERGEN_NAMES,
        UNIT_NAMES,
        qty_text,
        unit_price,
        problem,
        Spinner,
        ErrorBox,
        Chips,
    }
    ui.kit ++> pages.plan { money, problem, Spinner, ErrorBox, Chips }
    ui.kit ++> pages.shopping { money, qty_text, problem, Spinner, ErrorBox }
    ui.auth ++> pages.layout { AuthPanel }
}
