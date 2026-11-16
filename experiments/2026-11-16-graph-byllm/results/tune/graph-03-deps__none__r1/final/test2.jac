node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

def add_dep(a: Task, b: Task, hard: bool = True) -> None {
    a +>:DependsOn:hard=hard:+> b;
}

with entry {
    t1 = Task(name="a");
    t2 = Task(name="b");
    add_dep(t1, t2, hard=True);
    x = [t1 -->];
    print(x);
    print(len(x));
    print(x[0]);
    print(x[0].name);
}
