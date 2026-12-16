test "a draft matches the larder and saving adds only what is new" {
    flour = root ++> Ingredient(name="Plain flour", unit="g", price=0.002, allergens=["gluten"]);
    parsed = ParsedRecipe(
        name=" Pancakes ",
        servings=0,
        steps=["Whisk", " ", "Fry"],
        items=[
            ParsedItem(
                name="Flour",
                quantity=200.0,
                unit="g",
                larder_name="plain flour",
                allergens=[],
                price_per_unit=0.0,
            ),
            ParsedItem(
                name="Egg",
                quantity=2.0,
                unit="piece",
                larder_name="",
                allergens=["egg", "odd"],
                price_per_unit=0.3,
            ),
            ParsedItem(
                name="Milk",
                quantity=300.0,
                unit="cup",
                larder_name="",
                allergens=["dairy"],
                price_per_unit=0.001,
            ),
        ],
    );
    d = to_draft(parsed);
    assert d.name == "Pancakes" and d.servings == 1 and d.steps == ["Whisk", "Fry"];
    assert d.items[0].match_id == jid(flour) and d.items[0].name == "Plain flour";
    assert d.items[1].match_id == "" and d.items[1].allergens == ["egg"];
    assert d.items[2].unit == "g";
    saved = save_draft(d);
    assert saved.ok;
    assert len(my_ingredients()) == 3;
    r = find_recipe(saved.id);
    assert r is not None and r.contains() == ["gluten", "dairy", "egg"];
    again = save_draft(d);
    assert not again.ok and "already have" in again.error;
}
