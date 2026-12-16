"""The rules a plan keeps, and the problems of a plan that breaks them: loops, and items with the wrong people or sizes."""

def loop_problems -> list[str];
def item_problems(it: Item) -> list[str];
def rule_problems -> list[str];
