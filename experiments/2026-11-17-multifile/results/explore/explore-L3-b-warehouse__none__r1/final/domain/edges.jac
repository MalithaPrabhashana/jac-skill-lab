import from domain.nodes { Warehouse, Shelf, Product }

edge Holds: Warehouse --> Shelf {}

edge Stocks: Shelf --> Product {
    has quantity: int = 0;
}
