node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker ReachCounter {
    has visited: set[Person];

    can traverse with Person entry {
        for p in [->:Friend:->] {
            if p not in self.visited {
                self.visited.add(p);
                visit p;
            }
        }
    }
}

def count_reachable(start: Person) -> int {
    counter = ReachCounter(visited={start});
    counter spawn start;
    return len(counter.visited) - 1;
}
