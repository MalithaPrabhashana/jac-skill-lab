import from services.events { add_event }
import from services.booking { book, cancel }
import from core.models { Tier }
import from core.errors { SoldOut }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("CONCERT", "Autumn Concert", 2, 1500);
    add_event("PLAY", "Winter Play", 1, 800);

    t1 = book("CONCERT", "Alice", Tier.STANDARD);
    t2 = book("CONCERT", "Bob", Tier.VIP);
    t3 = book("PLAY", "Carl", Tier.STANDARD);

    print("Booked ticket", t1.id, "for", t1.holder);
    print("Booked ticket", t2.id, "for", t2.holder, "(VIP, paid", t2.price, ")");
    print("Booked ticket", t3.id, "for", t3.holder);

    try {
        book("PLAY", "Dana", Tier.STANDARD);
    } except SoldOut {
        print("PLAY is sold out, as expected");
    }

    cancel(t1.id);

    print("CONCERT revenue:", revenue("CONCERT"));
    print("CONCERT holders:", holders("CONCERT"));
    print("PLAY revenue:", revenue("PLAY"));
    print("PLAY holders:", holders("PLAY"));
}
