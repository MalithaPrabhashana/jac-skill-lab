import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    reset();
    add_event("CONF1", "Jac Conference", 2, 1000);
    add_event("WORKSHOP", "Jac Workshop", 5, 500);

    book("CONF1", "Alice", Tier.STANDARD);
    book("CONF1", "Bob", Tier.VIP);

    try {
        book("CONF1", "Carol", Tier.STANDARD);
    } except SoldOut as e {
        print(f"Sold out: {e}");
    }

    t3 = book("WORKSHOP", "Dave", Tier.STANDARD);
    cancel(t3.id);

    print(f"CONF1 revenue: {revenue('CONF1')}");
    print(f"CONF1 holders: {holders('CONF1')}");
}
