graph layers {
    model | web | ui.kit;

    """The rules of each caller's kitchen: larder, recipes, AI helpers and the week, with no endpoints."""
    layer kitchen { larder | cookbook | assist | week; }

    """The endpoints a signed-in caller's pages call, each a thin call into the kitchen."""
    layer service { calls.*; }

    """What the browser shows: one page per route, and the layout around them."""
    layer screens { pages.*; }
}

graph spaces {
    space api: native { larder | cookbook | assist | week | calls.*; }
    space site: browser { entry web; pages.* | ui.*; }

    app kitchen { run api; serve site; }
}

graph import {
    edge Types: model --> kitchen | service | screens;
    edge Rules: kitchen --> service;
    edge Calls: service --> screens;
    edge Kit: ui.kit --> screens;

    model ++> [
        larder { ALLERGENS, UNITS, IngredientForm, IngredientView },
        cookbook {
            ALLERGENS,
            IngredientView,
            RecipeRef,
            RecipeForm,
            RecipeCard,
            UseView,
            AllergenSource,
            AllergenView,
            RecipeDetail,
            UseOptions,
        },
        assist {
            ALLERGENS,
            UNITS,
            DraftItem,
            RecipeDraft,
            DraftResult,
            Substitute,
            SubstituteResult,
            RecipeForm,
        },
        calls.larder { IngredientForm, IngredientView },
        calls.recipes { RecipeForm, RecipeCard, RecipeDetail, UseOptions },
        calls.ai { RecipeDraft, DraftResult, RecipeCard, SubstituteResult },
        pages.larder { ALLERGENS, UNITS, IngredientForm, IngredientView },
        pages.index { RecipeForm, RecipeCard },
        pages.recipe {
            RecipeDetail,
            UseOptions,
            RecipeForm,
            RecipeRef,
            UseView,
            AllergenSource,
            SubstituteResult,
        },
        pages.paste { ALLERGENS, UNITS, DraftItem, RecipeDraft, IngredientView },
        week { DAYS, PlanEntry, ShoppingLine, ShoppingList, WeekView, RecipeRef },
        calls.week { WeekView },
        pages.plan { DAYS, WeekView, PlanEntry },
    ]
    larder ++> [
        cookbook { Ingredient, clean_name, find_ingredient, ingredients, ingredient_view },
        assist {
            Ingredient,
            clean_name,
            find_ingredient,
            ingredients,
            ingredient_named,
            add_ingredient,
        },
        calls.larder { edit_ingredient },
        week { ingredients },
    ]
    cookbook ++> [
        assist { Recipe, allergens_of, make_recipe, add_use, ingredient_totals },
        calls.larder { ingredient_views, drop_ingredient },
        calls.recipes {
            recipe_cards,
            recipe_card,
            make_recipe,
            recipe_detail_of,
            find_recipe,
            edit_recipe,
            drop_recipe,
            add_use,
            take_use,
            use_options_for,
        },
        calls.ai { recipe_card, find_recipe },
        week { Recipe, find_recipe, ingredient_totals, per_serving, recipes },
    ]
    assist ++> calls.ai { read_pasted_text, save_draft_now, substitutes_for }
    week ++> [
        calls.week { week_view, plan_meal, resize_meal, unplan_meal, clear_plan },
        calls.recipes { unplan_recipe },
    ]
    calls.week ++> pages.plan { week_plan, plan_recipe, set_plan_servings, unplan, clear_week }
    calls.larder ++> [
        pages.larder { list_ingredients, save_ingredient, delete_ingredient },
        pages.paste { list_ingredients },
    ]
    calls.recipes ++> [
        pages.index { list_recipes, create_recipe },
        pages.recipe {
            recipe_detail,
            use_options,
            update_recipe,
            set_use,
            remove_use,
            delete_recipe,
        },
    ]
    calls.ai ++> [
        pages.paste { read_pasted, save_draft },
        pages.recipe { suggest_substitutes },
    ]
    ui.kit ++> [
        pages.larder { Loading, Problem, Empty, money, unit_price },
        pages.index { Loading, Problem, Empty, money },
        pages.recipe { Loading, Problem, Empty, money, amount },
        pages.paste { Loading, Problem, unit_price, amount },
        pages.plan { Loading, Problem, Empty, money, unit_price, measure },
    ]

    include larder ++> week { Ingredient }
    include cookbook ++> week { UsesIngredient, UsesRecipe }
}
