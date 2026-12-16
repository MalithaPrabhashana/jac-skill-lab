"""The garden's questions: what needs water, what is ready, what fits a bed, and what a removal affects.

A plant helps another only when they share a bed, so what a removal affects spreads from planting to
planting inside a bed: a walker follows it, each planting once, however far it goes.
"""

import from datetime { date }

obj Advice {
    has bed: str,
        room_left: int,
        good: list[str] = [],
        fine: list[str] = [],
        bad: list[str] = [];
}

walker Spread {
    has starts: list[Planting],
        seen: set[str] = set(),
        found: list[Planting] = [];

    can begin with Root entry;
    can step with Planting entry;
}

def needs_water -> list[Planting];

def ready_to_harvest -> list[Planting];

def what_fits(bed_name: str) -> Advice;

def removing(plant_name: str, bed_name: str) -> list[Planting];

def all_plantings -> list[Planting];
