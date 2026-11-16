node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker ReachCounter {
    has visited: set[str] = set();

    can on_person with Person entry {
        if jid(here) in self.visited {
            skip;
        }
        self.visited.add(jid(here));
        visit [->:Friend:->];
    }
}

def count_reachable(start: Person) -> int {
    result = start spawn ReachCounter();
    return len(result.visited) - 1;
}
