obj Money {
    has cents: int = 0;

    def add(other: Money) -> Money {
        return Money(cents=self.cents + other.cents);
    }

    def subtract(other: Money) -> Money {
        return Money(cents=self.cents - other.cents);
    }

    def format -> str {
        sign = "-" if self.cents < 0 else "";
        whole = abs(self.cents) // 100;
        frac = abs(self.cents) % 100;
        return f"{sign}${whole}.{frac:02d}";
    }
}
