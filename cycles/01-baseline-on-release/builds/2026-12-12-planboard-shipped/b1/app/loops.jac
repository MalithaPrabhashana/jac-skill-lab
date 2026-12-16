obj Loop {
    has items: list[Item];

    def tell -> str;
}

walker Route {
    has origin: Item,
        goal: Item,
        came: dict[str, Item] = {},
        path: list[Item] = [];

    can step with Item entry;
}

walker Peel {
    has backward: bool,
        left: dict[str, int] = {};

    def before(item: Item) -> list[Item];

    def after(item: Item) -> list[Item];

    can begin with Plan entry;

    can peel with Item entry;
}

def loop_through(item: Item, other: Item) -> Loop | None;

def loops_in(plan: Plan) -> list[Loop];

def add_wait(item: Item, other: Item, gap: int = 0, reason: str = "");
