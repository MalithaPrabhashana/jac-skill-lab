test "a new task has no dependencies and is ready" {
    s = Store();
    t = s.add("write report");
    assert t.id == 1;
    assert [r.id for r in s.ready()] == [1];
}

test "a task waits for its dependency" {
    s = Store();
    a = s.add("design");
    b = s.add("build");
    s.depend(b.id, a.id);
    assert [r.id for r in s.ready()] == [a.id];
    s.complete(a.id);
    assert [r.id for r in s.ready()] == [b.id];
}

test "a task cannot depend on itself" {
    s = Store();
    a = s.add("design");
    assert s.depend(a.id, a.id) is not None;
}

test "a dependency cannot close a cycle" {
    s = Store();
    a = s.add("a");
    b = s.add("b");
    s.depend(b.id, a.id);
    assert s.depend(a.id, b.id) is not None;
}

test "a store round-trips through json" {
    s = Store();
    a = s.add("design");
    b = s.add("build");
    s.depend(b.id, a.id);
    s.complete(a.id);
    loaded = Store.from_json(s.to_json());
    assert [t.title for t in loaded.tasks] == ["design", "build"];
    assert [r.id for r in loaded.ready()] == [b.id];
}
