node Person {
    has name: str;
}

edge Friend: Person --> Person {}

walker ReachCounter {
    has start_node: Person;
    has visited: list[Person] = [];

    can on_person with Person entry {
        if here == self.start_node {
            visit [->:Friend:->];
            skip;
        }
        if here in self.visited {
            skip;
        }
        self.visited.append(here);
        visit [->:Friend:->];
    }
}

def count_reachable(start: Person) -> int {
    result = start spawn ReachCounter(start_node=start);
    return len(result.visited);
}
