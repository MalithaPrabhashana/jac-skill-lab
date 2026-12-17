"""The jellyfish that drift across the pool in a wavy line: where each one is, and how it swims."""

import from math { sin }
import from random { uniform }

glob JELLY_R: float = 22.0;

obj Jelly {
    has x: float,
        base: float,
        speed: float,
        phase: float = 0.0;

    def y -> float;

    def step(dt: float);
}

def make_jellies(count: int, speed: float) -> list[Jelly];
