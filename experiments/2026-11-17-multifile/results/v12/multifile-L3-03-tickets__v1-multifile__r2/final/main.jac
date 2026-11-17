import from core.models { Tier }
import from core.errors { SoldOut }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    reset();
    add_event("gig", "Gig Night", 2, 1000);
    add_event("play", "The Play", 1, 2000);

    book("gig", "alice", Tier.STANDARD);
    t2 = book("gig", "bob", Tier.VIP);
    book("play", "carol", Tier.STANDARD);

    try {
        book("play", "dave", Tier.STANDARD);
    } except SoldOut as e {
        print("Could not book for 'play': " + str(e));
    }

    cancel(t2.id);

    print("Revenue for 'gig': " + str(revenue("gig")));
    print("Holders for 'gig': " + str(holders("gig")));
    print("Revenue for 'play': " + str(revenue("play")));
    print("Holders for 'play': " + str(holders("play")));
}
