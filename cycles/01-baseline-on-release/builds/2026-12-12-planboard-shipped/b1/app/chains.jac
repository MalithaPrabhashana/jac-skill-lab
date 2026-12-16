obj Link {
    has item: Item,
        steps: int;
}

walker Chain {
    has reports: list[Link] = [],
        steps: dict[str, int] = {};

    def onward(item: Item) -> list[Item] abst;

    can follow with Item entry;
}

walker Blockers(Chain) {
    override def onward(item: Item) -> list[Item];
}

walker Impact(Chain) {
    override def onward(item: Item) -> list[Item];
}

walker Unowned(Blockers) {
    has found: Link | None = None;

    can judge with Task entry;
}

def blockers(item: Item) -> list[Link];

def impact(item: Item) -> list[Link];

def unowned(item: Item) -> Link | None;

def ready(plan: Plan) -> list[Item];
