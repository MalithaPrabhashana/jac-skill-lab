node Task {
    has name: str;
}
edge DependsOn: Task --> Task {
    has hard: bool = True;
}

walker CountPrereqs {
    has visited: set[Task] = set();

    can count with Task entry {
        deps = [here ->:DependsOn:->];
        for d in deps {
            if d not in self.visited {
                self.visited.add(d);
                visit d;
            }
        }
    }
}

def all_prereqs(t: Task) -> int {
    w = CountPrereqs(visited={t});
    t spawn w;
    return len(w.visited) - 1;
}

with entry {
    t1 = Task(name="a");
    t2 = Task(name="b");
    t3 = Task(name="c");
    t1 +>:DependsOn:hard=True:+> t2;
    t2 +>:DependsOn:hard=True:+> t3;
    t3 +>:DependsOn:hard=True:+> t1;
    print(all_prereqs(t1));
}
