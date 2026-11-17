import from domain.nodes { Warehouse, Shelf, Product }

walker Restock {
    has changed: int = 0;

    can start with Warehouse entry {
        visit [-->];
    }

    can scan_shelf with Shelf entry {
        visit [-->];
    }

    can scan_product with Product entry {
        if here.stock < here.minimum {
            here.stock = here.minimum;
            self.changed += 1;
        }
    }
}
