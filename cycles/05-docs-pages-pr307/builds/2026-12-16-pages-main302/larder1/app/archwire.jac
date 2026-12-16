graph layers {
    """The server: each cook's kept graph and the calls the pages make of it."""
    layer server { svc.*; }

    """The pages a cook visits, one per route."""
    layer screens { pages.*; }

    """The parts the pages are drawn with."""
    layer parts { ui.*; }

    model | web;
}

graph spaces {
    space api: native { svc.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app larder { run api; serve site; }
}

graph import {
    edge Model: model --> server | screens | parts;
    edge Calls: server --> screens | parts;
    edge Parts: parts --> screens;

    model ++> svc.larder { ALLERGENS, UNITS, Outcome, IngredientInput, IngredientView }
    model ++> pages.larder { ALLERGENS, UNITS, Outcome, IngredientInput, IngredientView }
    svc.store ++> svc.larder { Ingredient, UsesIngredient, find_ingredient, ingredient_named }
    model ++> svc.recipes {
        ALLERGENS,
        Outcome,
        RecipeInput,
        RecipeSummary,
        UseView,
        AllergenSource,
        AllergenTrace,
        UsedInView,
        RecipeDetail,
        Choice,
    }
    svc.store ++> svc.recipes {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        Cooks,
        find_ingredient,
        find_recipe,
        recipe_named,
    }
    model ++> [
        pages.recipes { Outcome, RecipeInput, RecipeSummary },
        pages.recipe { Outcome, RecipeInput, RecipeDetail, UseView, AllergenTrace, Choice },
        pages.index { RecipeSummary },
    ]
    model ++> svc.ai {
        ALLERGENS,
        UNITS,
        Outcome,
        DraftLine,
        RecipeDraft,
        DraftResult,
        Substitute,
        SubstituteResult,
    }
    svc.store ++> svc.ai {
        Ingredient,
        Recipe,
        UsesIngredient,
        UsesRecipe,
        find_ingredient,
        find_recipe,
        ingredient_named,
        recipe_named,
    }
    svc.recipes ++> svc.ai { trace_allergens, ingredient_qty, recipe_servings }
    model ++> svc.plan { Outcome, PlanItem, ShoppingLine, ShoppingList }
    svc.store ++> svc.plan {
        Ingredient,
        Recipe,
        PlanEntry,
        Cooks,
        UsesIngredient,
        UsesRecipe,
        find_recipe,
    }
    svc.recipes ++> svc.plan { ingredient_qty, recipe_servings, serving_cost }
    svc.larder ++> [
        pages.larder { list_ingredients, save_ingredient, delete_ingredient },
        pages.index { list_ingredients },
    ]
    svc.recipes ++> [
        pages.recipes { list_recipes, save_recipe },
        pages.recipe { get_recipe, save_recipe, delete_recipe, set_use, remove_use, use_choices },
        pages.import { use_choices },
        pages.index { list_recipes },
        pages.plan { list_recipes },
    ]
    ui.kit ++> [
        pages.larder { ErrorNote, Spinner, EmptyState, AllergenChips, unit_price },
        pages.index { ErrorNote, AllergenChips, money },
        pages.recipes { ErrorNote, Spinner, EmptyState, AllergenChips, money },
        pages.recipe { ErrorNote, Spinner, EmptyState, AllergenChips, money, amount, trim_number },
        pages.import { ErrorNote, Spinner, trim_number },
    ]
    ui.auth ++> pages.layout { AuthScreen }
    model ++> [
        pages.plan { DAYS, Outcome, PlanItem, RecipeSummary },
        pages.shopping { ShoppingList },
    ]
    svc.plan ++> [
        pages.plan { list_plan, add_to_plan, set_plan_servings, remove_from_plan, clear_plan },
        pages.shopping { shopping_list },
    ]
    ui.kit ++> [
        pages.plan { ErrorNote, Spinner, money, trim_number },
        pages.shopping { ErrorNote, Spinner, EmptyState, money, amount },
    ]
    ui.swaps ++> pages.recipe { SubstitutePanel }
    ui.kit ++> [
        ui.swaps { ErrorNote, Spinner },
    ]
    model ++> [
        ui.swaps { SubstituteResult },
        pages.import { ALLERGENS, UNITS, Outcome, DraftLine, RecipeDraft, DraftResult, Choice },
    ]
    svc.ai ++> [
        ui.swaps { suggest_substitutes },
        pages.import { draft_from_text, save_draft },
    ]
}
