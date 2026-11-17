import from services.events { add_event }
import from services.booking { book, cancel }
import from core.models { Tier }
import from core.errors { SoldOut }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("CONCERT", "Big Concert", 2, 5000);
    add_event("PLAY", "Stage Play", 1, 3000);

    book("CONCERT", "Alice", Tier.STANDARD);
    t_vip = book("CONCERT", "Bob", Tier.VIP);
    book("PLAY", "Carol", Tier.STANDARD);

    try {
        book("PLAY", "Dave", Tier.STANDARD);
    } except SoldOut as e {
        print("Sold out:", e);
    }

    cancel(t_vip.id);

    print("CONCERT revenue:", revenue("CONCERT"));
    print("CONCERT holders:", holders("CONCERT"));
    print("PLAY revenue:", revenue("PLAY"));
    print("PLAY holders:", holders("PLAY"));
}
