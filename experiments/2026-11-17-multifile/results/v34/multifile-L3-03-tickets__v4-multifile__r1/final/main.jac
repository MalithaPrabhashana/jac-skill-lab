import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    reset();

    add_event("CONCERT", "Jac Live", 2, 1000);
    add_event("WORKSHOP", "Jac 101", 5, 500);

    book("CONCERT", "Alice", Tier.STANDARD);
    book("CONCERT", "Bob", Tier.VIP);
    ticket = book("WORKSHOP", "Carol", Tier.STANDARD);

    try {
        book("CONCERT", "Dave", Tier.STANDARD);
    } except SoldOut as e {
        print("Caught SoldOut: " + str(e));
    }

    cancel(ticket.id);

    print("CONCERT revenue: " + str(revenue("CONCERT")));
    print("CONCERT holders: " + str(holders("CONCERT")));
    print("WORKSHOP revenue: " + str(revenue("WORKSHOP")));
    print("WORKSHOP holders: " + str(holders("WORKSHOP")));
}
