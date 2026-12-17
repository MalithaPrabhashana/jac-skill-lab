"""The money rules: amounts, shares, balances and the fewest payments that settle them.

Every amount is an integer number of cents, so shares add up to the amount to the cent."""

obj Charge {
    has payer: str,
        cents: int,
        shares: dict[str, int];
}

obj Account {
    has user: str,
        paid: int,
        owed: int,
        balance: int;
}

obj Suggestion {
    has payer: str,
        payee: str,
        cents: int;
}

glob MOST_PEOPLE_FOR_FEWEST: int = 12;

def parse_cents(text: str) -> int;

def show_cents(cents: int) -> str;

def split_equal(total: int, people: list[str]) -> dict[str, int];

def plan_shares(
    total: int, split: str, payer: str, members: list[str], lines: list[ShareLine]
) -> dict[str, int];

def charges_of(trip: Trip) -> list[Charge];

def accounts(charges: list[Charge], members: list[str]) -> list[Account];

def balances(charges: list[Charge], members: list[str]) -> dict[str, int];

def settle_group(names: list[str], vals: list[int], group: list[int]) -> list[Suggestion];

def settle(bal: dict[str, int]) -> list[Suggestion];
