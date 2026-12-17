"""Money in whole cents: amounts, shares that add up to the cent, and the fewest payments that settle balances."""

def parse_amount(text: str) -> int;

def format_cents(cents: int) -> str;

def split_equal(total: int, people: int) -> list[int];

def shares_for(total: int, sharers: list[str], exact: dict[str, int]) -> dict[str, int];

def zero_groups(bal: list[int]) -> list[list[int]];

def settle(balances: dict[str, int]) -> list[tuple[str, str, int]];
