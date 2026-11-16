import from main { Task, add_dep, hard_deps, dependents, ready, all_prereqs, drop_soft }

test "hard deps only, sorted" {
    a = Task(name="a"); c = Task(name="c"); b = Task(name="b"); s = Task(name="s");
    add_dep(a, c); add_dep(a, b); add_dep(a, s, hard=False);
    assert hard_deps(a) == ["b", "c"];
}

test "default dependency is hard" {
    a = Task(name="a"); b = Task(name="b");
    add_dep(a, b);
    assert hard_deps(a) == ["b"];
}

test "dependents follow edges backwards" {
    base = Task(name="base"); x = Task(name="x"); y = Task(name="y"); z = Task(name="z");
    add_dep(x, base); add_dep(y, base, hard=False); add_dep(base, z);
    assert dependents(base) == ["x", "y"];
    assert dependents(z) == ["base"];
}

test "ready needs every dependency done" {
    a = Task(name="a"); b = Task(name="b"); c = Task(name="c", done=True); d = Task(name="d");
    add_dep(a, c); add_dep(b, c); add_dep(b, d, hard=False);
    assert ready([a, b, c, d]) == ["a", "d"];
}

test "done tasks are not ready" {
    a = Task(name="a", done=True);
    assert ready([a]) == [];
}

test "prereqs chain" {
    a = Task(name="a"); b = Task(name="b"); c = Task(name="c");
    add_dep(a, b); add_dep(b, c);
    assert all_prereqs(a) == 2;
    assert all_prereqs(c) == 0;
}

test "prereqs shared node counted once" {
    a = Task(name="a"); b = Task(name="b"); c = Task(name="c"); d = Task(name="d");
    add_dep(a, b); add_dep(a, c); add_dep(b, d); add_dep(c, d);
    assert all_prereqs(a) == 3;
}

test "prereqs with a cycle back to start" {
    a = Task(name="a"); b = Task(name="b"); c = Task(name="c");
    add_dep(a, b); add_dep(b, c); add_dep(c, a);
    assert all_prereqs(a) == 2;
}

test "prereqs follow soft deps too" {
    a = Task(name="a"); b = Task(name="b");
    add_dep(a, b, hard=False);
    assert all_prereqs(a) == 1;
}

test "drop soft removes only soft, only outgoing" {
    a = Task(name="a"); h = Task(name="h"); s1 = Task(name="s1"); s2 = Task(name="s2"); o = Task(name="o");
    add_dep(a, h); add_dep(a, s1, hard=False); add_dep(a, s2, hard=False); add_dep(o, a, hard=False);
    assert drop_soft(a) == 2;
    assert hard_deps(a) == ["h"];
    assert all_prereqs(a) == 1;
    assert dependents(a) == ["o"];
}
