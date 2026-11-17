import from domain.nodes { Warehouse, Shelf, Product }
import from domain.edges { Holds, Stocks }

def build_warehouse -> Warehouse {
    warehouse = Warehouse(name="Main Warehouse");

    shelf_a = Shelf(label="A1");
    shelf_b = Shelf(label="B1");

    warehouse +>:Holds:+> shelf_a;
    warehouse +>:Holds:+> shelf_b;

    bolts = Product(name="Bolts", stock=40, minimum=20);
    screws = Product(name="Screws", stock=5, minimum=15);
    washers = Product(name="Washers", stock=12, minimum=10);

    shelf_a +>:Stocks(quantity=40):+> bolts;
    shelf_a +>:Stocks(quantity=5):+> screws;
    shelf_b +>:Stocks(quantity=12):+> washers;

    return warehouse;
}
