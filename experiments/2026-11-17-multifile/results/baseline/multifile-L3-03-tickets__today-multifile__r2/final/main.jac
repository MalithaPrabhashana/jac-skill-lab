import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    reset();

    add_event("CONCERT", "Autumn Concert", 2, 5000);
    add_event("EXPO", "Tech Expo", 10, 2000);

    book("CONCERT", "Alice", Tier.STANDARD);
    book("CONCERT", "Bob", Tier.VIP);
    book("EXPO", "Carol", Tier.STANDARD);

    try {
        book("CONCERT", "Dave", Tier.STANDARD);
    } except SoldOut {
        print("CONCERT is sold out, could not book Dave");
    }

    cancel(1);

    print(f"CONCERT revenue: {revenue('CONCERT')}");
    print(f"CONCERT holders: {holders('CONCERT')}");
    print(f"EXPO revenue: {revenue('EXPO')}");
    print(f"EXPO holders: {holders('EXPO')}");
}
