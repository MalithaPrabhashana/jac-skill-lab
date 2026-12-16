graph layers {
    model | web;

    """The server: each cook's larder and recipes, the AI features, and the week plan."""
    layer server { kitchen | ai | week; }

    """The pages, one per route, and the layout around them."""
    layer screens { pages.*; }

    """The pieces the pages share: the sign-in screen and small widgets."""
    layer parts { ui.*; }
}

graph spaces {
    space api: native { kitchen | ai | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Types: model --> server | screens | parts;
    edge Calls: server --> screens | parts;
    edge Parts: parts --> screens;

    model ++> [
        kitchen {
            IngredientInfo,
            Saved,
            RecipeSummary,
            UseInfo,
            AllergenInfo,
            UsedInInfo,
            RecipeDetail,
        },
        pages.larder { IngredientInfo, Saved },
        pages.index { RecipeSummary, Saved },
        pages.recipe { IngredientInfo, RecipeSummary, RecipeDetail, UseInfo, Saved },
    ]
    kitchen ++> [
        pages.larder { list_ingredients, save_ingredient, delete_ingredient },
        pages.index { list_recipes, save_recipe },
        pages.recipe {
            list_ingredients,
            list_recipes,
            get_recipe,
            save_recipe,
            delete_recipe,
            set_use,
            remove_use,
        },
    ]
    ui.kit ++> [
        pages.larder { Loading, ErrorNote, AllergenTags },
        pages.index { Loading, ErrorNote, AllergenTags, money },
        pages.recipe { Loading, ErrorNote, money },
    ]
    ui.auth ++> pages.layout { AuthScreen }
    model ++> [
        ai { RecipeDraft, DraftItem, ImportResult, Saved, Suggestion, SubstituteResult },
        pages.import { RecipeDraft, DraftItem, ImportResult, IngredientInfo, Saved },
        ui.substitutes { Suggestion, SubstituteResult },
    ]
    kitchen ++> ai {
        ALLERGENS,
        UNITS,
        Recipe,
        Ingredient,
        Uses,
        my_ingredients,
        find_ingredient,
        ingredient_named,
        find_recipe,
        recipe_named,
        check_recipe,
        check_ingredient,
        clean_allergens,
        clean_steps,
    }
    kitchen ++> pages.import { list_ingredients }
    ai ++> [
        pages.import { import_recipe, save_draft },
        ui.substitutes { find_substitutes },
    ]
    ui.kit ++> pages.import | ui.substitutes { Loading, ErrorNote }
    ui.substitutes ++> pages.recipe { SubstitutesPanel }
    model ++> [
        week { PlanItem, ShopLine, Shopping, Saved },
        pages.plan { PlanItem, RecipeSummary, Saved },
        pages.shopping { Shopping },
    ]
    kitchen ++> week { Food, Ingredient, Recipe, Uses, find_recipe }
    kitchen ++> pages.plan { list_recipes }
    week ++> [
        pages.plan { list_plan, add_to_plan, set_plan_servings, remove_from_plan, clear_plan },
        pages.shopping { shopping_list },
    ]
    ui.kit ++> pages.plan | pages.shopping { Loading, ErrorNote, money }
}
