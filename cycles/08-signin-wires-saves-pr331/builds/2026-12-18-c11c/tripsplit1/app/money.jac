"""Money to the cent: reading an amount, splitting it equally, and the fewest payments that settle a trip."""

glob MAX_CENTS: int = 1000000000,
     EXACT_LIMIT: int = 16;

def parse_amount(text: str) -> int;

def split_equal(total: int, n: int) -> list[int];

def zero_sum_groups(names: list[str], vals: list[int]) -> list[list[int]];

def settle_up(balances: dict[str, int]) -> list[tuple[str, str, int]];
