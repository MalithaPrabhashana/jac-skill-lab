test "a read recipe becomes a draft matched against the larder and recipes" {
    flour = root ++> Ingredient(name="Flour", unit="g", price=0.002, allergens=["gluten"]);
    sauce = root ++> Recipe(name="Tomato sauce", servings=4);
    read = ReadRecipe(
        name=" Flatbread ",
        servings=0,
        steps=["Mix.", " ", "Bake."],
        items=[
            ReadItem(
                name="plain flour",
                quantity=200.0,
                unit="g",
                matches="flour",
                allergens=[],
                price_guess=0.0,
            ),
            ReadItem(
                name="tomato sauce",
                quantity=240.0,
                unit="ml",
                matches="Tomato sauce",
                allergens=[],
                price_guess=0.0,
            ),
            ReadItem(
                name="sesame oil",
                quantity=10.0,
                unit="tbsp",
                matches="",
                allergens=["Soy", "sesame"],
                price_guess=0.02,
            ),
        ],
    );
    d = draft_from(read);
    assert d.name == "Flatbread" and d.servings == 1 and d.steps == ["Mix.", "Bake."];
    assert d.items[0].existing_id == jid(flour)
        and d.items[0].unit == "g"
        and d.items[0].allergens == ["gluten"];
    assert d.items[1].kind == "recipe"
        and d.items[1].existing_id == jid(sauce)
        and d.items[1].quantity == 1.0;
    assert d.items[2].existing_id == ""
        and d.items[2].unit == "g"
        and d.items[2].allergens == ["soy"];
    assert d.items[2].name == "Sesame oil";
    assert import_problem(d) == "";
}

test "a draft is refused when it clashes or repeats an item" {
    root ++> Recipe(name="Pancakes", servings=4);
    clash = Draft(name="pancakes", servings=2, steps=[], items=[]);
    assert "already have" in import_problem(clash);
    twice = Draft(
        name="Crepes",
        servings=2,
        steps=[],
        items=[
            DraftItem(name="Milk", quantity=100.0, unit="ml"),
            DraftItem(name="milk", quantity=50.0, unit="ml"),
        ],
    );
    assert "twice" in import_problem(twice);
    nothing = Draft(
        name="Crepes", servings=2, steps=[], items=[DraftItem(name="Milk", quantity=0.0, unit="ml")]
    );
    assert "more than zero" in import_problem(nothing);
}
