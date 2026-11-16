node Task {
    has name: str;
}
edge DependsOn: Task --> Task {
    has hard: bool = True;
}

def drop_soft(t: Task) -> int {
    targets = [t ->:DependsOn:hard==False:->];
    for target in targets {
        t del ->:DependsOn:hard==False:-> target;
    }
    return len(targets);
}

with entry {
    t1 = Task(name="a");
    t2 = Task(name="b");
    t3 = Task(name="c");
    t1 +>:DependsOn:hard=False:+> t2;
    t1 +>:DependsOn:hard=True:+> t3;
    n = drop_soft(t1);
    print(n);
    print([t1 ->:DependsOn:->]);
}
