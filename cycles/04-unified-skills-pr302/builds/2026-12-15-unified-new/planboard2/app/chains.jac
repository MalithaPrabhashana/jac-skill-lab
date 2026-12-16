"""Chains of waits: what holds an item up, what moves when it slips, and the loops a wait would close."""

walker Spread {
    has steps: dict[str, int] = {},
        reached: list[Item] = [],
        parent: dict[str, Item] = {},
        goal: str = "";

    def onward(at: Item) -> list[Item];

    can spread with Item entry;
}

walker Upstream(Spread) {
    override def onward(at: Item) -> list[Item];
}

walker Downstream(Spread) {
    override def onward(at: Item) -> list[Item];
}

walker FirstUnowned(Upstream) {
    has hits: list[Item] = [],
        hit_steps: int = -1;

    can look with Item entry;
}

obj Link {
    has it: Item,
        steps: int;
}

def nearest_first(w: Spread) -> list[Link];

def blocked_by(it: Item) -> list[Link];

def impact(it: Item) -> list[Link];

def loop_through(waiter: Item, before: Item) -> list[str];

def add_wait(waiter: Item, before: Item, gap: int, reason: str);

def remove_wait(waiter: Item, before: Item);

def ready_items -> list[Item];

def unowned(it: Item) -> Link | None;
