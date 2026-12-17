"""Money in whole cents: how an amount splits to the cent, each balance, and the fewest transfers that settle them."""

obj Entry {
    has payer: str,
        amount: int,
        shares: dict[str, int];
}

def parse_cents(text: str) -> int;

def cents_text(c: int) -> str;

def split_equal(total: int, users: list[str]) -> dict[str, int];

def exact_problem(total: int, shares: dict[str, int]) -> str;

def balances(users: list[str], entries: list[Entry]) -> dict[str, int];

def pair_up(names: list[str], vals: list[int]) -> list[Transfer];

def best_groups(vals: list[int]) -> list[list[int]];

def settle(bal: dict[str, int]) -> list[Transfer];
