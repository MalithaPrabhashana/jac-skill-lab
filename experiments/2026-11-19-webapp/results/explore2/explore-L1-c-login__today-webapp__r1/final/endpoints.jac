"""login - Server-Side Data Layer.

Each logged-in user has their own isolated root. `def:protect` requires a
valid session and runs its query against the caller's own root, so the
`Counter` node attached there is private to that user.
"""

node Counter {
    has visits: int = 0;
}

def:protect get_visits -> int {
    existing = [root -->][?:Counter];
    if existing {
        return existing[0].visits;
    }
    return 0;
}

def:protect add_visit -> int {
    existing = [root -->][?:Counter];
    if existing {
        existing[0].visits = existing[0].visits + 1;
        return existing[0].visits;
    }
    counter = root ++> Counter(visits=1);
    return counter.visits;
}
