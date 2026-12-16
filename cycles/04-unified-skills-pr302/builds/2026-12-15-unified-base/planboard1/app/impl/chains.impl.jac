impl Reach.step with Item entry {
    if not self.steps {
        self.steps[here.name] = 0;
    }
    nexts = [<-:WaitsFor:<-] if self.forward else [->:WaitsFor:->];
    fresh: list[Item] = [];
    for n in sort_items(nexts) {
        if self.steps.get(n.name, -1) == 0 {
            self.looped = True;
        }
        if n.name not in self.steps {
            self.steps[n.name] = self.steps[here.name] + 1;
            self.found.append(Reached(item=n, steps=self.steps[n.name]));
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindUnowned.step with Item entry {
    if not self.steps {
        self.steps[here.name] = 0;
    } elif needs_owner(self.board, here) {
        self.found = Reached(item=here, steps=self.steps[here.name]);
        disengage;
    }
    fresh: list[Item] = [];
    for n in sort_items([->:WaitsFor:->]) {
        if n.name not in self.steps {
            self.steps[n.name] = self.steps[here.name] + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindPath.step with Item entry {
    if here.name == self.goal {
        self.reached = True;
        disengage;
    }
    fresh: list[Item] = [];
    for n in sort_items([->:WaitsFor:->]) {
        if n.name not in self.came_from {
            self.came_from[n.name] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl needs_owner(b: Board, it: Item) -> bool {
    return not isinstance(it, Milestone) and not b.is_done(it) and b.owner_of(it) is None;
}

impl blocked_by(it: Item) -> list[Reached] {
    return nearest_first((it spawn Reach()).found);
}

impl impact(it: Item) -> list[Reached] {
    return nearest_first((it spawn Reach(forward=True)).found);
}

impl ready(b: Board) -> list[Item] {
    out: list[Item] = [];
    for it in b.items() {
        if b.is_done(it) or isinstance(it, Milestone) {
            continue;
        }
        if all([b.is_done(before) for before in [it ->:WaitsFor:->]]) {
            out.append(it);
        }
    }
    return out;
}

impl unowned(b: Board, it: Item) -> Reached | None {
    return (it spawn FindUnowned(board=b)).found;
}

impl wait_path(start: Item, goal: Item) -> list[Item] {
    w = start spawn FindPath(goal=goal.name, came_from={start.name: start});
    if not w.reached {
        return [];
    }
    path = [goal];
    while path[-1].name != start.name {
        path.append(w.came_from[path[-1].name]);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(it: Item, before: Item) -> list[Item] {
    if it == before {
        return [it, it];
    }
    back = wait_path(before, it);
    if not back {
        return [];
    }
    return [it] + back;
}

impl loop_text(names: list[str]) -> str {
    steps = [f"{names[i]} waits for {names[i + 1]}" for i in range(len(names) - 1)];
    return ", ".join(steps);
}

impl nearest_first(found: list[Reached]) -> list[Reached] {
    return sorted(found, key=lambda (r: Reached) -> tuple[int, str] { (r.steps, r.item.name) });
}

impl in_loop(it: Item) -> bool {
    return (it spawn Reach()).looped;
}
