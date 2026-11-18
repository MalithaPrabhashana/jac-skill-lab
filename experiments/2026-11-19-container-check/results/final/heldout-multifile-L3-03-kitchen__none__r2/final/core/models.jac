enum Station { GRILL, FRY, COLD }

enum Status { OPEN, READY, PAID }

obj Dish {
    has name: str,
        price: int,
        station: Station;
}

obj Order {
    has id: int,
        table: int,
        dishes: list[str] = [],
        status: Status = Status.OPEN;
}
