"""Money in whole cents: splitting amounts, reading and printing them, and the fewest payments that settle balances."""

obj Transfer {
    has payer: int,
        payee: int,
        cents: int;
}

def split_equal(total: int, count: int) -> list[int];

def split_exact_ok(total: int, parts: list[int]) -> bool;

def fmt_cents(cents: int) -> str;

def parse_cents(text: str) -> int;

def exact_blocks(vals: list[int]) -> list[list[int]];

def pair_off(members: list[int], balances: list[int]) -> list[Transfer];

def settle_plan(balances: list[int]) -> list[Transfer];
