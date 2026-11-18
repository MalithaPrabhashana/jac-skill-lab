enum Tier {
    STANDARD,
    VIP
}

obj Event {
    has code: str;
    has name: str;
    has capacity: int;
    has base_price: int;

    def price_for(tier: Tier) -> int;
}

obj Ticket {
    has id: int;
    has event_code: str;
    has holder: str;
    has tier: Tier;
    has price: int;
}
