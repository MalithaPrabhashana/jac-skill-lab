"""Shared types for the kitchen order system."""

enum Station {
    GRILL,
    FRY,
    COLD
}

enum Status {
    OPEN,
    READY,
    PAID
}

obj Dish {
    has name: str;
    has price: int;
    has station: Station;
}

obj Order {
    has id: int;
    has table: int;
    has dishes: list[str] = [];
    has status: Status = Status.OPEN;
}
