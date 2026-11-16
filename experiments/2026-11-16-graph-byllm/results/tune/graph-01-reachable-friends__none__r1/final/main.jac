node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker Counter {
    has visited: set[Person] = set();
    has count: int = 0;

    can traverse with Person entry {
        neighbors = [->:Friend:-> ];
        for p in neighbors {
            if p not in self.visited {
                self.visited.add(p);
                self.count += 1;
                visit p;
            }
        }
    }
}

def count_reachable(start: Person) -> int {
    c = Counter();
    c.visited.add(start);
    c spawn start;
    return c.count;
}
