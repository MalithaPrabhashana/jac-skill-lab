test "names match across plurals, case, hyphens and a trailing unit" {
    assert name_key("Tomatoes") == name_key("tomato");
    assert name_key("Eggs") == name_key("egg");
    assert name_key("Mozzarella (g)") == name_key("mozzarella");
    assert name_key("Olive-oil") == name_key("olive oil");
    assert name_key("Glass") == "glass";
}
