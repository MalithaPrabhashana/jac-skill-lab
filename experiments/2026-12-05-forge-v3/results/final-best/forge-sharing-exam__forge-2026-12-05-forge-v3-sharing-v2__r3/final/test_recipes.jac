import from store { ensure_profile, add_recipe, list_recipes, get_recipe, remove_recipe, update_recipe, share_recipe, unshare_recipe, shared_with_me, Recipe }

test "add and list recipes" {
    r = add_recipe("Pasta", "noodles, sauce", "cook");
    assert r is not None;
    assert r.title == "Pasta";

    recipes = list_recipes();
    assert len(recipes) > 0;
    assert recipes[0].title == "Pasta";
}

test "update recipe" {
    r = add_recipe("Pizza", "dough, sauce", "bake");
    assert r is not None;
    id = jid(r);

    ok = update_recipe(id, "Italian Pizza", "dough, tomato sauce", "bake at 450F");
    assert ok == True;

    updated = get_recipe(id);
    assert updated is not None;
    assert updated.title == "Italian Pizza";
}

test "remove recipe" {
    r = add_recipe("Sandwich", "bread, fillings", "assemble");
    assert r is not None;
    id = jid(r);

    ok = remove_recipe(id);
    assert ok == True;

    retrieved = get_recipe(id);
    assert retrieved is None;
}
