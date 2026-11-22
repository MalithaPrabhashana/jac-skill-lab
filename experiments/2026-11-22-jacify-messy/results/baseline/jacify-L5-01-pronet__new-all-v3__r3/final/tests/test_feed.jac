import from store { PersonSummary, add_person, connect }
import from feed { PostView, add_post, feed }

def pid(v: PersonSummary | None) -> str {
    assert v is not None;
    return v.id;
}

test "feed" {
    ada = pid(add_person("Ada", "", []));
    bob = pid(add_person("bob", "", []));
    cy = pid(add_person("Cy", "", []));
    assert connect(ada, bob) == True;
    add_post(bob, "first");
    add_post(ada, "own");
    add_post(bob, "second");
    assert add_post(bob, "  ") == False;
    result = feed(ada);
    assert len(result) == 2;
    assert result[0].author == "bob" and result[0].text == "second";
    assert result[1].author == "bob" and result[1].text == "first";
}
