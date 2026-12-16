impl Chain.step with Item entry {
    here_steps = self.steps.get(jid(here), 0);
    nexts = [here <-:WaitsFor:<-] if self.forward else [here ->:WaitsFor:->];
    for n in nexts {
        key = jid(n);
        if key in self.steps {
            continue;
        }
        self.steps[key] = here_steps + 1;
        self.found.append(Reach(item=n, steps=here_steps + 1));
        visit n;
    }
}

impl FirstUnowned.step with Item entry {
    here_steps = self.steps.get(jid(here), 0);
    for n in [here ->:WaitsFor:->] {
        key = jid(n);
        if key in self.steps {
            continue;
        }
        self.steps[key] = here_steps + 1;
        if needs_owner(n) {
            self.found = Reach(item=n, steps=here_steps + 1);
            disengage;
        }
        visit n;
    }
}

impl blocked_by(it: Item) -> list[Reach] {
    w = it spawn Chain(forward=False, steps={jid(it): 0});
    return w.found;
}

impl impact(it: Item) -> list[Reach] {
    w = it spawn Chain(forward=True, steps={jid(it): 0});
    return w.found;
}

impl needs_owner(it: Item) -> bool {
    return not isinstance(it, Milestone) and is_open(it) and owner_of(it) is None;
}

impl first_unowned(it: Item) -> Reach | None {
    w = it spawn FirstUnowned(steps={jid(it): 0});
    return w.found;
}

impl ready_items -> list[Item] {
    return [
        it
        for it in all_items()
        if not isinstance(it, Milestone)
            and is_open(it)
            and all([is_done(on) for on in [it ->:WaitsFor:->]])
    ];
}

impl PathTo.step with Item entry {
    if here is self.goal {
        self.reached = True;
        disengage;
    }
    for n in [here ->:WaitsFor:->] {
        key = jid(n);
        if key in self.came_from {
            continue;
        }
        self.came_from[key] = here;
        visit n;
    }
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = start spawn PathTo(goal=goal, came_from={jid(start): start});
    if not w.reached {
        return [];
    }
    path = [goal];
    at = goal;
    while at is not start {
        at = w.came_from[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(waiter: Item, on: Item) -> list[Item] {
    if waiter is on {
        return [waiter, waiter];
    }
    back = path_between(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl loop_text(loop: list[Item]) -> str {
    return " waits for ".join([it.name for it in loop]);
}

impl collect_loops(
    it: Item, color: dict[str, int], stack: list[Item], seen: set[str], loops: list[list[Item]]
) {
    color[jid(it)] = 1;
    stack.append(it);
    for n in [it ->:WaitsFor:->] {
        state = color.get(jid(n), 0);
        if state == 0 {
            collect_loops(n, color, stack, seen, loops);
        } elif state == 1 {
            at = 0;
            for (i, s) in enumerate(stack) {
                if s is n {
                    at = i;
                }
            }
            cycle = stack[at:];
            names = [c.name for c in cycle];
            first = names.index(min(names));
            turned = cycle[first:] + cycle[:first];
            key = "\n".join([c.name for c in turned]);
            if key not in seen {
                seen.add(key);
                loops.append(turned + [turned[0]]);
            }
        }
    }
    stack.pop();
    color[jid(it)] = 2;
}

impl find_loops -> list[list[Item]] {
    color: dict[str, int] = {};
    loops: list[list[Item]] = [];
    seen: set[str] = set();
    for it in all_items() {
        if color.get(jid(it), 0) == 0 {
            collect_loops(it, color, [], seen, loops);
        }
    }
    return loops;
}
