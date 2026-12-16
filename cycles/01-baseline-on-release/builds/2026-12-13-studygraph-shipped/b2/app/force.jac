import math;

obj Spot {
    has x: float,
        y: float;
}

def fan(count: int, pairs: list[tuple[int, int]], start: int) -> list[Spot];

def settle(count: int, pairs: list[tuple[int, int]], start: int, rounds: int) -> list[Spot];

def crossings(spots: list[Spot], pairs: list[tuple[int, int]]) -> int;

def place(count: int, pairs: list[tuple[int, int]]) -> list[Spot];
