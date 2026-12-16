test "a fresh board has nothing ready" {
    b = Board();
    assert b.ready() == [];
}

test "a task with no dependencies is ready" {
    b = Board();
    b.add("buy milk");
    assert [t.title for t in b.ready()] == ["buy milk"];
}

test "a task is not ready until its dependency is done" {
    b = Board();
    shop = b.add("buy milk");
    cook = b.add("make soup");
    b.depend(cook.id, shop.id);
    assert [t.title for t in b.ready()] == ["buy milk"];
    b.complete(shop.id);
    assert [t.title for t in b.ready()] == ["make soup"];
}

test "a done task is never ready again" {
    b = Board();
    t = b.add("buy milk");
    b.complete(t.id);
    assert b.ready() == [];
}

test "a task cannot depend on itself" {
    b = Board();
    t = b.add("buy milk");
    raised = False;
    try {
        b.depend(t.id, t.id);
    } except ValueError {
        raised = True;
    }
    assert raised;
}

test "a dependency cycle is refused" {
    b = Board();
    a = b.add("a");
    c = b.add("c");
    b.depend(c.id, a.id);
    raised = False;
    try {
        b.depend(a.id, c.id);
    } except ValueError {
        raised = True;
    }
    assert raised;
}

test "an unknown task id is refused" {
    b = Board();
    raised = False;
    try {
        b.complete(99);
    } except ValueError {
        raised = True;
    }
    assert raised;
}
