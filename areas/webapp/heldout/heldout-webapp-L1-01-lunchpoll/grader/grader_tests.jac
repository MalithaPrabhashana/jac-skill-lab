# The contract's names, from main or the file main imports them from (see grader_api.jac).
import from grader_api { API }

def vote(name: str) -> int {
    return API.vote(name);
}

def tally -> list[any] {
    return API.tally();
}

def choices -> list[any] {
    return [c for c in [root -->] if isinstance(c, API.Choice)];
}

def choice_named(name: str) -> list[any] {
    return [c for c in choices() if c.name == name];
}

test "first vote creates a choice on root with 1 vote" {
    assert vote("ramen") == 1;
    found = choice_named("ramen");
    assert len(found) == 1;
    assert found[0].votes == 1;
}

test "repeat votes add to the same choice" {
    assert vote("curry") == 1;
    assert vote("curry") == 2;
    assert vote("curry") == 3;
    assert len(choice_named("curry")) == 1;
    assert choice_named("curry")[0].votes == 3;
}

test "names are trimmed and lowercased" {
    assert vote("  Sushi ") == 1;
    assert vote("SUSHI") == 2;
    assert vote("sushi") == 3;
    assert len(choice_named("sushi")) == 1;
    assert len(choice_named("Sushi")) == 0;
}

test "blank vote returns 0 and stores nothing" {
    before = len(choices());
    assert vote("") == 0;
    assert vote("   ") == 0;
    assert len(choices()) == before;
}

test "tally returns every choice with its count" {
    vote("bagel");
    vote("bagel");
    vote("soup");
    got = {c.name: c.votes for c in tally()};
    assert got["bagel"] == 2;
    assert got["soup"] == 1;
    assert len(tally()) == len(choices());
}

test "tally orders by votes, most first" {
    vote("aa1");
    for i in range(3) {
        vote("zz3");
    }
    vote("mm2");
    vote("mm2");
    names = [c.name for c in tally() if c.name in ["aa1", "mm2", "zz3"]];
    assert names == ["zz3", "mm2", "aa1"];
}

test "tally breaks ties by name a to z" {
    vote("tie-c");
    vote("tie-a");
    vote("tie-b");
    names = [c.name for c in tally() if c.name.startswith("tie-")];
    assert names == ["tie-a", "tie-b", "tie-c"];
}
