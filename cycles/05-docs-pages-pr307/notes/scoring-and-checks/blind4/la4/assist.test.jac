test "a read recipe matches the larder and keeps only known units and allergens" {
    root ++> Ingredient(name="Whole milk", unit="ml", price=0.001, allergens=["dairy"]);
    sauce = root ++> Recipe(name="Pesto", servings=4);
    read = ReadRecipe(
        name="  Green   pasta ",
        servings=0,
        steps=["Boil pasta", " ", "Stir in pesto"],
        items=[
            ReadItem(
                name="whole MILK",
                quantity=100.0,
                unit="ml",
                is_recipe=False,
                price_per_unit=0.5,
                allergens=[],
                original="100ml milk",
            ),
            ReadItem(
                name="pesto",
                quantity=2.0,
                unit="piece",
                is_recipe=True,
                price_per_unit=0.0,
                allergens=[],
                original="2 servings pesto",
            ),
            ReadItem(
                name="Pine nuts",
                quantity=20.0,
                unit="tbsp",
                is_recipe=False,
                price_per_unit=0.04,
                allergens=["Nuts", "seeds"],
                original="20 pine nuts",
            ),
            ReadItem(
                name="Air",
                quantity=0.0,
                unit="g",
                is_recipe=False,
                price_per_unit=0.0,
                allergens=[],
                original="air",
            ),
        ],
    );
    d = draft_from(read);
    assert d.name == "Green pasta";
    assert d.servings == 1;
    assert d.steps == ["Boil pasta", "Stir in pesto"];
    assert len(d.items) == 3;
    assert d.items[0].existing_id != ""
        and d.items[0].name == "Whole milk"
        and d.items[0].price == 0.001;
    assert d.items[1].kind == "recipe" and d.items[1].existing_id == jid(sauce);
    assert d.items[2].existing_id == ""
        and d.items[2].unit == "piece"
        and d.items[2].allergens == ["nuts"];
}
