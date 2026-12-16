glob larder: list[IngredientInfo] = [
         IngredientInfo(id="i1", name="Plain flour", unit="g", price=0.002, allergens=["gluten"]),
         IngredientInfo(id="i2", name="Whole milk", unit="ml", price=0.001, allergens=["dairy"]),
     ],
     recipes: list[RecipeCard] = [
         RecipeCard(
             id="r1",
             name="Béchamel",
             servings=4,
             cost_per_serving=0.2,
             allergens=["gluten", "dairy"],
         ),
     ];

def line(
    name: str,
    qty: float,
    unit: str,
    larder_match: str = "",
    recipe_match: str = "",
    allergens: list[str] = [],
) -> ReadItem {
    return ReadItem(
        name=name,
        quantity=qty,
        unit=unit,
        larder_match=larder_match,
        recipe_match=recipe_match,
        allergens=allergens,
        note="",
    );
}

test "a read recipe matches the larder and keeps new ingredients apart" {
    read = ReadRecipe(
        name="  Cauliflower   cheese ",
        servings=0,
        steps=["Boil the cauliflower.", " ", "Bake."],
        items=[
            line("Flour", 30.0, "g", larder_match="Plain flour"),
            line("whole milk", 400.0, "ml"),
            line("Cheddar", 100.0, "g", allergens=["Dairy", "peanut"]),
            line("Cauliflower", 1.0, "head"),
            line("White sauce", 2.0, "servings", recipe_match="béchamel"),
            line("Cheddar", 50.0, "g", allergens=["dairy"]),
        ],
    );
    d = to_draft(read, larder, recipes);
    assert d.name == "Cauliflower cheese";
    assert d.servings == 1;
    assert d.steps == ["Boil the cauliflower.", "Bake."];
    assert [i.kind for i in d.items] == ["ingredient", "ingredient", "new", "new", "recipe"];
    assert d.items[0].ref_id == "i1" and d.items[0].unit == "g";
    assert d.items[1].name == "Whole milk" and d.items[1].ref_id == "i2";
    assert d.items[2].allergens == ["dairy"];
    assert d.items[2].quantity == 150.0;
    assert d.items[3].unit == "g";
    assert d.items[4].ref_id == "r1" and d.items[4].unit == "servings";
}

test "culprits are the last ingredient of each path, with the recipe that holds it" {
    paths = [
        ["Parmesan"],
        ["Béchamel", "Butter"],
        ["Béchamel", "Whole milk"],
        ["Béchamel", "Butter"],
    ];
    found = culprits_of(paths, "Lasagne");
    assert [c.ingredient for c in found] == ["Parmesan", "Butter", "Whole milk"];
    assert [c.in_recipe for c in found] == ["Lasagne", "Béchamel", "Béchamel"];
}
