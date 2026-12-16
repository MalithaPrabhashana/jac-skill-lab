# expect: E1229 x2, E0109 x2
def pair(text: str) -> tuple[int, int] by llm();

def scorer(text: str) -> Callable[[int], int] by llm();
