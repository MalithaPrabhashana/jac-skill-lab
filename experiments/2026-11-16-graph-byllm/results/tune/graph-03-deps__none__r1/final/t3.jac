node Task {
    has name: str;
}
edge DependsOn: Task --> Task {
    has hard: bool = True;
}
with entry {
    t1 = Task(name="a");
    t2 = Task(name="b");
    t1 +>:DependsOn:hard=True:+> t2;
    x = [t1 ->:DependsOn:hard==True:->];
    y = [t1 ->:DependsOn:hard==False:->];
    print(x);
    print(y);
    z = [t2 <-:DependsOn:<-];
    print(z);
}
