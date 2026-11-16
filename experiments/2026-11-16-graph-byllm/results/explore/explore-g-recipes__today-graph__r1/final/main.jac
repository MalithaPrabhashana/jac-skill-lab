node Recipe {
    has name: str;
}

node Ingredient {
    has name: str;
}

edge Needs: Recipe --> Ingredient {
    has grams: int;
}

def big_ingredients(recipe: Recipe) -> list[Ingredient] {
    # Ingredients this recipe needs more than 100g of, via an edge-attribute filter.
    return [recipe ->:Needs:grams > 100:->];
}

walker CheckPantry {
    has pantry: dict[str, int];
    has makeable: list[str] = [];
    has reports: list[list[str]] = [];

    can start with Root entry {
        visit [-->[?:Recipe]];
    }

    can check with Recipe entry {
        targets: list[Ingredient] = [here ->:Needs:->];
        needs: list[Needs] = [edge here ->:Needs:->];
        can_make = True;
        for (ingredient, need) in zip(targets, needs) {
            have = self.pantry.get(ingredient.name, 0);
            if have < need.grams {
                can_make = False;
            }
        }
        if can_make {
            self.makeable.append(here.name);
        }
    }

    can finish with Root exit {
        report self.makeable;
    }
}

with entry:__main__ {
    flour = Ingredient(name="flour");
    milk = Ingredient(name="milk");
    egg = Ingredient(name="egg");
    tomato = Ingredient(name="tomato");
    salt = Ingredient(name="salt");
    lettuce = Ingredient(name="lettuce");
    oil = Ingredient(name="oil");

    pancakes = Recipe(name="Pancakes");
    pancakes +>:Needs(grams=200):+> flour;
    pancakes +>:Needs(grams=250):+> milk;
    pancakes +>:Needs(grams=60):+> egg;

    soup = Recipe(name="Tomato Soup");
    soup +>:Needs(grams=400):+> tomato;
    soup +>:Needs(grams=5):+> salt;

    salad = Recipe(name="Salad");
    salad +>:Needs(grams=150):+> lettuce;
    salad +>:Needs(grams=300):+> tomato;
    salad +>:Needs(grams=20):+> oil;

    root ++> pancakes;
    root ++> soup;
    root ++> salad;

    pantry: dict[str, int] = {
        "flour": 500,
        "milk": 100,
        "egg": 100,
        "tomato": 1000,
        "salt": 50,
        "oil": 10
    };

    print(f"Pantry: {pantry}");
    print("");

    print("--- Ingredients needed in quantities over 100g ---");
    for recipe in [pancakes, soup, salad] {
        names = [ing.name for ing in big_ingredients(recipe)];
        print(f"{recipe.name}: {names}");
    }
    print("");

    print("--- Recipes that can be made from the pantry ---");
    result = root spawn CheckPantry(pantry=pantry);
    makeable = result.reports[0] if result.reports else [];
    for name in makeable {
        print(f"  can make: {name}");
    }
    for recipe in [pancakes, soup, salad] {
        if recipe.name not in makeable {
            print(f"  cannot make: {recipe.name}");
        }
    }
}
