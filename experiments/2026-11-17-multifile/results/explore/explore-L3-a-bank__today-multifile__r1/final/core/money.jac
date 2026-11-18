"""Money represented as integer cents to avoid floating point error."""

obj Money {
    has cents: int = 0;

    def add(other: Money) -> Money {
        return Money(cents=self.cents + other.cents);
    }

    def subtract(other: Money) -> Money {
        return Money(cents=self.cents - other.cents);
    }
}

def format_money(money: Money) -> str {
    sign = "-" if money.cents < 0 else "";
    whole = abs(money.cents) // 100;
    frac = abs(money.cents) % 100;
    return f"{sign}${whole}.{frac:02d}";
}
