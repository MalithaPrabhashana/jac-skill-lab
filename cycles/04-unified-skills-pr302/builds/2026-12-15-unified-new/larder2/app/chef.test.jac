test "a read recipe is matched to the larder and to the cook's recipes" {
    root ++> Ingredient(name="Plain flour", unit="g", price=0.002, allergens=["gluten"]);
    root ++> Recipe(name="Pesto", servings=4);
    read = ReadRecipe(
        name=" Pesto pasta ",
        servings=0,
        steps=["Boil pasta.", "", "Stir in pesto."],
        items=[
            ReadItem(
                name="Flour",
                quantity=236.588,
                unit="g",
                said="1 cup",
                larder_name="plain flour",
                is_recipe=False,
                price_per_unit=0.0,
                allergens=[],
            ),
            ReadItem(
                name="Pesto",
                quantity=2.0,
                unit="servings",
                said="4 tbsp",
                larder_name="Pesto",
                is_recipe=True,
                price_per_unit=0.0,
                allergens=[],
            ),
            ReadItem(
                name="Pine nuts",
                quantity=30.0,
                unit="kg",
                said="30g",
                larder_name="",
                is_recipe=False,
                price_per_unit=0.03,
                allergens=["Nuts", "shellfish"],
            ),
        ],
    );
    d = to_draft(read);
    assert d.name == "Pesto pasta";
    assert d.servings == 4;
    assert d.steps == ["Boil pasta.", "Stir in pesto."];
    assert [i.match_kind for i in d.items] == ["ingredient", "recipe", "new"];
    assert d.items[0].name == "Plain flour" and d.items[0].qty == 236.6;
    assert d.items[1].unit == "servings";
    assert d.items[2].unit == "g" and d.items[2].allergens == ["nuts"];
    assert draft_problem(d) == "";
}

test "a draft with a bad quantity or a taken name is refused" {
    root ++> Recipe(name="Soup", servings=2);
    item = DraftItem(
        name="Leek",
        qty=0.0,
        unit="g",
        said="",
        match_kind="new",
        match_id="",
        price=0.01,
        allergens=[],
    );
    assert draft_problem(Draft(name="Leek soup", servings=2, steps=[], items=[item])).startswith(
        "Give Leek"
    );
    assert "already have a recipe"
        in draft_problem(Draft(name="soup", servings=2, steps=[], items=[item]));
    assert "uses nothing" in draft_problem(Draft(name="Broth", servings=2, steps=[], items=[]));
}
