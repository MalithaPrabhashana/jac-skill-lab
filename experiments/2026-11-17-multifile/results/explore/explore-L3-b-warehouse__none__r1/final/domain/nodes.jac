node Warehouse {
    has name: str = "Main Warehouse";
}

node Shelf {
    has label: str = "";
}

node Product {
    has name: str = "";
    has stock: int = 0;
    has minimum: int = 0;
}
