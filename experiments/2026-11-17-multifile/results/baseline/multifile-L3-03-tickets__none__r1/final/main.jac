import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("CONCERT", "Autumn Concert", 2, 1000);
    add_event("EXPO", "Tech Expo", 50, 500);

    book("CONCERT", "Alice", Tier.STANDARD);
    vip_ticket = book("CONCERT", "Bob", Tier.VIP);
    book("EXPO", "Carol", Tier.STANDARD);

    try {
        book("CONCERT", "Dana", Tier.STANDARD);
    } except SoldOut as e {
        print(f"Could not book: {e}");
    }

    cancel(vip_ticket.id);

    print(f"CONCERT revenue: {revenue('CONCERT')}");
    print(f"CONCERT holders: {holders('CONCERT')}");
    print(f"EXPO revenue: {revenue('EXPO')}");
    print(f"EXPO holders: {holders('EXPO')}");
}
