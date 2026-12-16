walker Release {
    has left: dict[str, int] = {},
        order: list[Item] = [];

    can open_plan with Plan entry;

    can release with Item entry;
}

def in_order(plan: Plan) -> list[Item];

def settle(plan: Plan) -> list[Milestone];

obj Step {
    has item: Item,
        away: int;
}

walker Chain {
    has away: dict[str, int] = {},
        found: list[Step] = [];

    def onward(at: Item, near: list[Item]) -> list[Item];
}

walker BlockedBy(Chain) {
    can back with Item entry;
}

walker Impact(Chain) {
    can ahead with Item entry;
}

walker Unowned(Chain) {
    has nearest: Step | None = None;

    can look with Task entry;

    can back with Item entry;
}

def blocked_by(item: Item) -> list[Step];

def impact(item: Item) -> list[Step];

def unowned(item: Item) -> Step | None;

def ready(plan: Plan) -> list[Item];

walker Route {
    has goal: Item,
        start: str,
        came: dict[str, Item] = {},
        path: list[Item] = [];

    can look with Item entry;

    def trace(last: Item);
}

def loop_through(item: Item, needed: Item) -> list[Item];

def loop_text(loop: list[Item]) -> str;

def knots(items: list[Item]) -> dict[str, int];

def find_loops(plan: Plan, most: int) -> list[list[Item]];
