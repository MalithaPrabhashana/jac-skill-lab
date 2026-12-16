"""Chains of waiting: what holds an item up, what moves when it slips, what can start now, and loops.

Every walk here keeps the steps it has seen in a dict keyed by `jid`, so an item reached by many
paths is listed once and a loop in a hand-edited plan never makes a walk go round for ever."""

obj Hop {
    has item: Item,
        steps: int;
}

walker Reach {
    has forward: bool = True,
        steps: dict[str, int] = {},
        hops: list[Hop] = [];

    can step with Item entry;
}

walker FirstUnowned {
    has steps: dict[str, int] = {},
        found: Hop | None = None;

    can step with Item entry;
}

walker Route {
    has goal: Item,
        came_from: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can step with Item entry;
}

def blocked_by(it: Item) -> list[Hop];

def impact(it: Item) -> list[Hop];

def nearest_first(hops: list[Hop]) -> list[Hop];

def ready(plan: Plan) -> list[Item];

def unowned(it: Item) -> Hop | None;

def is_unowned(it: Item) -> bool;

def route(start: Item, goal: Item) -> list[Item];

def loop_if_waits(waiter: Item, on: Item) -> list[Item];

def loops(plan: Plan) -> list[list[Item]];

def tangles(plan: Plan) -> list[list[Item]];

def loop_text(cycle: list[Item]) -> str;
