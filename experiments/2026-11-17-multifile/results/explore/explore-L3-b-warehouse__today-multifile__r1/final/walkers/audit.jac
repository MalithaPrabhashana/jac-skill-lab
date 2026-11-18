import from domain.nodes { Warehouse, Shelf, Product }

walker Audit {
    has low_products: list[Product] = [];

    can start with Warehouse entry {
        visit [-->];
    }

    can check_shelf with Shelf entry {
        visit [-->];
    }

    can check_product with Product entry {
        if here.stock < here.min_level {
            self.low_products.append(here);
        }
    }
}
