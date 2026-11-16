node Ingredient {
    has name: str;
}

node Recipe {
    has name: str;
}

edge Needs: Recipe --> Ingredient {
    has grams: int = 0;
}

glob pantry: dict[str, int] = {
    "flour": 500,
    "sugar": 200,
    "egg": 180,
    "butter": 50,
    "cocoa": 80,
    "milk": 300,
};

def big_requirements(recipe: Recipe) -> list[str] {
    big = [recipe ->:Needs:grams > 100:->];
    return [ing.name for ing in big];
}

walker CookCheck {
    has reports: list[list[str]] = [];
    has makable: list[str] = [];
    has not_makable: list[str] = [];

    can on_root with Root entry {
        visit [-->[?:Recipe]];
    }

    can on_recipe with Recipe entry {
        can_make = True;
        for ing in [here ->:Needs:->] {
            needed = [edge here ->:Needs:-> ing][0];
            have = pantry.get(ing.name, 0);
            if have < needed.grams {
                can_make = False;
            }
        }
        if can_make {
            self.makable.append(here.name);
        } else {
            self.not_makable.append(here.name);
        }
    }

    can finish with Root exit {
        report self.makable;
        report self.not_makable;
    }
}

with entry {
    flour  = Ingredient(name="flour");
    sugar  = Ingredient(name="sugar");
    egg    = Ingredient(name="egg");
    butter = Ingredient(name="butter");
    cocoa  = Ingredient(name="cocoa");
    milk   = Ingredient(name="milk");

    pancakes = root ++> Recipe(name="pancakes");
    pancakes +>:Needs(grams=250):+> flour;
    pancakes +>:Needs(grams=50):+> sugar;
    pancakes +>:Needs(grams=120):+> egg;
    pancakes +>:Needs(grams=300):+> milk;

    cake = root ++> Recipe(name="chocolate cake");
    cake +>:Needs(grams=400):+> flour;
    cake +>:Needs(grams=300):+> sugar;   # more sugar than the pantry has
    cake +>:Needs(grams=150):+> egg;
    cake +>:Needs(grams=200):+> butter;  # more butter than the pantry has
    cake +>:Needs(grams=120):+> cocoa;

    cookies = root ++> Recipe(name="cookies");
    cookies +>:Needs(grams=150):+> flour;
    cookies +>:Needs(grams=80):+> sugar;
    cookies +>:Needs(grams=60):+> butter;  # more butter than the pantry has

    print("=== Pantry (grams available) ===");
    print(pantry);

    print("\n=== Ingredients needed over 100g, per recipe ===");
    for r in [pancakes, cake, cookies] {
        print(f"{r.name}: {big_requirements(r)}");
    }

    print("\n=== Which recipes can be made from the pantry? ===");
    result = root spawn CookCheck();
    print(f"Can make:     {result.reports[0]}");
    print(f"Cannot make:  {result.reports[1]}");
}
