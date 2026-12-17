"""Money to the cent: amounts as whole cents, read from text and shown as text, split into shares, and settled up.

Every amount is an int of cents, so sums are exact. A balance is what a member paid less what they
owe: positive is owed to them, negative they owe, and a trip's balances add up to zero."""

glob DIGITS: str = "0123456789",
     MOST_CENTS: int = 100000000000,
     EXACT_SEARCH: int = 16;

obj Debt {
    has debtor: int,
        creditor: int,
        cents: int;
}

def parse_cents(text: str) -> int | None;

def show_cents(cents: int) -> str;

def split_equal(total: int, count: int) -> list[int];

def settle(balances: list[int]) -> list[Debt];

def zero_groups(balances: list[int], owing: list[int]) -> list[list[int]];

def settle_group(balances: list[int], group: list[int]) -> list[Debt];

def cents_in(text: str) -> int;
