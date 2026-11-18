import from domain.nodes { Warehouse, Shelf, Product }

walker Restock {
    has changed: int = 0;

    can start with Warehouse entry {
        visit [-->];
    }

    can check_shelf with Shelf entry {
        visit [-->];
    }

    can check_product with Product entry {
        if here.stock < here.min_level {
            here.stock = here.min_level;
            self.changed += 1;
        }
    }
}
