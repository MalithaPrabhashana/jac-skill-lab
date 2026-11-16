import from main { Task, add_dep, hard_deps, dependents, ready, all_prereqs, drop_soft }

with entry:__main__ {
    a = root ++> Task(name="a");
    b = root ++> Task(name="b");
    c = root ++> Task(name="c");
    d = root ++> Task(name="d", done=True);

    add_dep(a, b, True);
    add_dep(b, c, True);
    add_dep(c, a, True);   # cycle a->b->c->a
    add_dep(a, d, False);

    print("dependents(c):", dependents(c));
    print("dependents(a):", dependents(a));
    print("all_prereqs(a):", all_prereqs(a));  # should be 3 (b, c, d), not counting a
    print("ready([a,b,c,d]):", ready([a, b, c, d]));  # none ready: a needs b,d done; b needs c; c needs a
    print("hard_deps(a):", hard_deps(a));  # only b
    print("drop_soft(a):", drop_soft(a));  # removes a->d soft, returns 1
    print("all_prereqs(a) after drop_soft:", all_prereqs(a));  # should be 2 now (b, c)
}
