"""Chains of waiting: what holds an item up, what moves when it slips, what is ready, and loops."""

walker Chain {
    has depth: dict[str, int] = {},
        parent: dict[str, str] = {},
        found: list[Item] = [],
        loops_back: bool = False;

    def onward(it: Item) -> list[Item];

    can step with Item entry;
}

walker Upstream(Chain) {
    override def onward(it: Item) -> list[Item];
}

walker Downstream(Chain) {
    override def onward(it: Item) -> list[Item];
}

walker Unowned(Upstream) {
    has plan: Plan,
        done: dict[str, bool],
        hit: Item | None = None;

    def stop_if_unowned(it: Item, owner: Person | None) -> bool;

    can at_task with Task entry;

    can at_approval with Approval entry;
}

obj Reach {
    has item: Item,
        steps: int;
}

def blocked_by(it: Item) -> Chain;

def impact(it: Item) -> Chain;

def reaches(walk: Chain) -> list[Reach];

def ready(plan: Plan) -> list[Item];

def nearest_unowned(plan: Plan, it: Item) -> Reach | None;

def loop_if_waits(it: Item, before: Item) -> list[str];

def find_loops(plan: Plan) -> list[list[str]];

def loop_text(names: list[str]) -> str;
