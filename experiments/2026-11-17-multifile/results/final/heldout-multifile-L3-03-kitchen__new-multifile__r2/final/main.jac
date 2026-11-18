import from core.store { reset }
import from tests.fixtures { seed_menu }
import from orders { open_order, add_to_order, mark_ready, pay }
import from reports.sales { revenue }

with entry:__main__ {
    reset();
    seed_menu();
    oid = open_order(5);
    add_to_order(oid, "burger");
    add_to_order(oid, "soda");
    mark_ready(oid);
    total = pay(oid);
    print("Order total:", total);
    print("Revenue:", revenue());
}
