import from domain.nodes { Warehouse, Shelf, Product }

walker Audit {
    has low: list[Product] = [];

    can start with Warehouse entry {
        visit [-->];
    }

    can scan_shelf with Shelf entry {
        visit [-->];
    }

    can scan_product with Product entry {
        if here.stock < here.minimum {
            self.low.append(here);
        }
    }
}
