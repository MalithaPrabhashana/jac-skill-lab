import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("GIG", "Indie Gig", 2, 1000);
    add_event("CONF", "Tech Conf", 1, 5000);

    book("GIG", "Alice", Tier.STANDARD);
    book("GIG", "Bob", Tier.VIP);
    ticket = book("CONF", "Carol", Tier.STANDARD);

    try {
        book("CONF", "Dave", Tier.STANDARD);
    } except SoldOut as e {
        print(f"Could not book Dave: {e}");
    }

    cancel(ticket.id);

    print(f"GIG revenue: {revenue('GIG')}");
    print(f"GIG holders: {holders('GIG')}");
    print(f"CONF revenue: {revenue('CONF')}");
    print(f"CONF holders: {holders('CONF')}");
}
