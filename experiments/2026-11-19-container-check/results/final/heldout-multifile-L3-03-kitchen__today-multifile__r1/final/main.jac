import from core.store { reset }
import from tests.fixtures { seed_menu }
import from orders { open_order, add_to_order, mark_ready, pay }
import from reports.sales { revenue }

with entry:__main__ {
    reset();
    seed_menu();

    order_id = open_order(4);
    add_to_order(order_id, "burger");
    add_to_order(order_id, "soda");
    mark_ready(order_id);
    pay(order_id);

    print(f"Revenue so far: {revenue()}");
}
