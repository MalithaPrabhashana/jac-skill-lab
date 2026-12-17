"""The money rules: amounts in whole cents, equal and exact shares, lines of who paid for whom, and each member's books."""

obj Share {
    has user: str,
        cents: int;
}

obj Line {
    has payer: str,
        cents: int,
        users: list[str],
        amounts: list[int],
        payment: bool;
}

obj Row {
    has user: str,
        paid: int = 0,
        owes: int = 0,
        sent: int = 0,
        got: int = 0,
        balance: int = 0;
}

def parse_cents(text: str) -> int;

def format_cents(cents: int) -> str;

def split_equal(total: int, count: int) -> list[int];

def plan_shares(
    total: int, mode: str, among: list[str], exact: dict[str, str], members: list[str]
) -> list[Share];

def books(members: list[str], lines: list[Line]) -> list[Row];

obj Transfer {
    has payer: str,
        payee: str,
        cents: int;
}

def fewest_payments(users: list[str], balances: list[int]) -> list[Transfer];

def settle_group(group: list[int], names: list[str], amounts: list[int]) -> list[Transfer];
