"""Chains of waits: what holds an item up, what moves when it slips, what is ready, and the loops a plan has."""

obj Step {
    has item: Item,
        steps: int;
}

walker Chain {
    has start: str,
        steps: dict[str, int] = {},
        parent: dict[str, Item] = {},
        found: list[Step] = [],
        closer: Item | None = None,
        hit: Step | None = None;

    def onward(it: Item) -> list[Item];

    def wanted(it: Item) -> bool;

    can step with Item entry;
}

walker Upstream(Chain) {}

walker Downstream(Chain) {
    override def onward(it: Item) -> list[Item];
}

walker FirstUnowned(Upstream) {
    override def wanted(it: Item) -> bool;
}

def nearest_first(found: list[Step]) -> list[Step];

def blocked_by(it: Item) -> list[Step];

def impact(it: Item) -> list[Step];

def unowned(it: Item) -> Step | None;

def ready -> list[Item];

def trace(w: Chain, last: Item) -> list[Item];

def loop_through(it: Item) -> list[Item];

def wait_would_loop(it: Item, on: Item) -> list[Item];

def find_loops -> list[list[Item]];

def loop_text(cyc: list[Item]) -> str;
