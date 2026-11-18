import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("gig", "Indie Concert", 2, 1000);
    add_event("play", "Stage Play", 1, 2000);

    book("gig", "Alice", Tier.STANDARD);
    book("gig", "Bob", Tier.VIP);
    play_ticket = book("play", "Carol", Tier.STANDARD);

    try {
        book("play", "Dave", Tier.STANDARD);
    } except SoldOut as e {
        print("Could not book: " + str(e));
    }

    cancel(play_ticket.id);

    print("Revenue for gig: " + str(revenue("gig")));
    print("Holders for gig: " + str(holders("gig")));
    print("Revenue for play: " + str(revenue("play")));
    print("Holders for play: " + str(holders("play")));
}
