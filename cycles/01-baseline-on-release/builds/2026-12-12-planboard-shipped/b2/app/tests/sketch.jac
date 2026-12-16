import from datetime { date }

def sketch(lines: list[str], start: str = "2026-01-05", holidays: list[str] = []) -> Plan;

def sketch_item(plan: Plan, name: str, size: str) -> Item;

def finish_items(plan: Plan, *called: str);

def steps(found: list[Step]) -> list[tuple[str, int]];

def names(items: list[Item]) -> list[str];
