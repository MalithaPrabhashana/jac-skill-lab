test "a name the model wrote with the larder's unit still matches" {
    assert bare_name("Olive oil (ml)") == "Olive oil";
    assert bare_name("  Salt ") == "Salt";
    assert bare_name("Chickpeas (cooked) (g)") == "Chickpeas (cooked)";
}
