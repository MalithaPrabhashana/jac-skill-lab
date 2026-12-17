"""Money in whole cents: reading and writing amounts, splitting them to the cent, and settling balances up."""

def fmt_cents(cents: int) -> str;

def parse_cents(text: str) -> int;

def cents_or(text: str, fallback: int) -> int;

def split_equal(total: int, ways: int) -> list[int];

def check_shares(total: int, parts: list[int]);

def zero_groups(amounts: list[int]) -> list[list[int]];

def settle_group(balances: list[int], group: list[int]) -> list[tuple[int, int, int]];

def settle(balances: list[int]) -> list[tuple[int, int, int]];
