walker Forward {
    has unmet: dict[str, int] = {},
        order: list[Item] = [];

    can start with Plan entry;

    can arrive with Item entry;
}

walker Settle(Forward) {
    can settle with Milestone entry;
}

obj Reached {
    has item: Item,
        steps: int;
}

walker Reach {
    has reports: list[Reached] = [],
        steps: dict[str, int] = {};

    def ahead(at: Item) -> list[Item] abst;

    can start with entry;

    can arrive with Item entry;
}

walker BlockedBy(Reach) {
    override def ahead(at: Item) -> list[Item];
}

walker Impact(Reach) {
    override def ahead(at: Item) -> list[Item];
}

walker Unowned(BlockedBy) {
    has found: Reached | None = None;

    can look with Item entry;
}

def ready(plan: Plan) -> list[Item];

walker Route {
    has goal: Item,
        came: dict[str, Item] = {},
        path: list[Item] = [];

    can start with entry;

    can look with Item entry;

    def trace;
}

def loop_text(items: list[Item]) -> str;

def closed_by(item: Item, other: Item) -> list[Item];

def loops(plan: Plan) -> list[list[Item]];
