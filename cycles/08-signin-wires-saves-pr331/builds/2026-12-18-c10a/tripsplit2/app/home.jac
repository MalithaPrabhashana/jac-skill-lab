"""What the home page asks of the server: the caller's trips with their balance in each, and starting or joining a trip."""

def card_of(p: Person, t: Trip) -> TripCard;

def:prot my_trips -> list[TripCard];

def:prot create_trip(name: str, currency: str) -> TripCard;

def:prot join_trip(code: str) -> TripCard;
