"""Money to the cent: amounts read and written as text, shares that add up exactly, and the fewest payments to settle."""

obj Move {
    has payer: str,
        payee: str,
        cents: int;
}

def parse_cents(text: str) -> int;

def fmt_cents(cents: int) -> str;

def split_equal(total: int, count: int) -> list[int];

def settle(balances: dict[str, int]) -> list[Move];

def settle_group(people: list[str], balances: dict[str, int]) -> list[Move];

def zero_sum_groups(people: list[str], balances: dict[str, int]) -> list[list[str]];
