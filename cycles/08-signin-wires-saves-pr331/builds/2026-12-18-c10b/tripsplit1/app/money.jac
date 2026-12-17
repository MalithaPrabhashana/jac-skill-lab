"""Money to the cent: amounts parsed and shown, shares split, and the fewest payments that settle balances."""

obj Move {
    has payer: str,
        payee: str,
        cents: int;
}

obj Side {
    has key: str,
        left: int;
}

def parse_cents(text: str) -> int;

def show_cents(cents: int) -> str;

def equal_split(total: int, count: int) -> list[int];

def settle(balances: dict[str, int]) -> list[Move];

def zero_sum_order(keys: list[str], amounts: list[int]) -> list[int];

def settle_group(group: list[tuple[str, int]]) -> list[Move];
