node Warehouse {
    has name: str;
}

node Shelf {
    has label: str;
}

node Product {
    has name: str;
    has stock: int;
    has min_level: int;
}
