import from domain.nodes { Warehouse, Shelf, Product }
import from domain.edges { Holds, Stocks }

def seed_warehouse -> Warehouse {
    warehouse = Warehouse(name="Main Warehouse");

    shelf_a = Shelf(label="A1");
    shelf_b = Shelf(label="B1");

    warehouse +>:Holds:+> shelf_a;
    warehouse +>:Holds:+> shelf_b;

    widget = Product(name="Widget", stock=10, min_level=5);
    gadget = Product(name="Gadget", stock=2, min_level=5);
    bolt = Product(name="Bolt", stock=0, min_level=20);

    shelf_a +>:Stocks(qty=10):+> widget;
    shelf_a +>:Stocks(qty=2):+> gadget;
    shelf_b +>:Stocks(qty=0):+> bolt;

    return warehouse;
}
