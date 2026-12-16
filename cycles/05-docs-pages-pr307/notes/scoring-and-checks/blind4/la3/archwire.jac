graph layers {
    model;

    """The server: the cook's graph and the endpoints that read and change it."""
    layer server { store | kitchen | ai | week; }

    """The pages a cook sees, and the parts they share."""
    layer site { web | pages.* | ui.*; }
}

graph spaces {
    space api: native { store | kitchen | ai | week; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Shared: model --> server | site;
    edge Served: server --> site;

    model ++> store {
        UNITS,
        ALLERGENS,
        IngredientView,
        RecipeSummary,
        UseView,
        AllergenSource,
        UsedInView,
        RecipeDetail,
    }
    model ++> ai {
        UNITS,
        ALLERGENS,
        Outcome,
        DraftItem,
        Draft,
        DraftResult,
        Suggestion,
        SuggestionResult,
    }
    store ++> ai {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        ingredient_named,
        recipe_named,
        my_ingredient,
        my_recipe,
        ingredient_problem,
        recipe_problem,
        allergen_paths,
        add_ingredients,
    }
    model ++> week { DAYS, Outcome, MealView, ShoppingItem, ShoppingList }
    store ++> week {
        Ingredient,
        Recipe,
        Meal,
        Cooks,
        Basket,
        UsesIngredient,
        UsesRecipe,
        my_recipe,
        serving_cost,
        add_ingredients,
    }
    model ++> kitchen { ALLERGENS, IngredientView, Outcome, RecipeSummary, RecipeDetail }
    store ++> kitchen {
        Ingredient,
        ingredient_problem,
        ingredient_named,
        my_ingredient,
        view_ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        recipe_problem,
        recipe_named,
        my_recipe,
        loop_through,
        Cooks,
        summarize,
        detail,
    }

    model ++> [
        pages.larder { IngredientView, Outcome, UNITS, ALLERGENS },
        pages.recipes { RecipeSummary, Outcome },
        pages.recipe {
            RecipeDetail,
            IngredientView,
            RecipeSummary,
            Outcome,
            AllergenSource,
            UsedInView,
            SuggestionResult,
            Suggestion,
        },
        pages.plan { MealView, ShoppingList, RecipeSummary, Outcome, DAYS },
        pages.paste {
            DraftItem,
            Draft,
            DraftResult,
            IngredientView,
            RecipeSummary,
            Outcome,
            UNITS,
            ALLERGENS,
        },
    ]
    week ++> pages.plan { plan, shopping_list, add_meal, remove_meal, clear_week, mark_got }
    ai ++> [
        pages.recipe { substitutes },
        pages.paste { read_pasted, save_draft },
    ]

    kitchen ++> [
        pages.larder { ingredients, save_ingredient, delete_ingredient },
        pages.recipes { recipes, save_recipe },
        pages.paste { ingredients, recipes },
        pages.plan { recipes },
        pages.recipe {
            recipe_detail,
            ingredients,
            recipes,
            save_recipe,
            delete_recipe,
            add_use,
            change_use,
            remove_use,
        },
    ]
    ui.parts ++> [
        pages.larder { Loading, ErrorNote, AllergenChips, unit_price },
        pages.recipes { Loading, ErrorNote, AllergenChips, money },
        pages.recipe { Loading, ErrorNote, AllergenChips, money, quantity },
        pages.paste { Loading, ErrorNote, AllergenChips },
        pages.plan { Loading, ErrorNote, money, quantity },
        pages.login { ErrorNote },
        pages.layout { Loading },
    ]
    ui.theme ++> pages.layout { ThemeToggle }
}
