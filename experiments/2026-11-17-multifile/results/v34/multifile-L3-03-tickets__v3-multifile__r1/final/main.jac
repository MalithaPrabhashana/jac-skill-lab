import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("gig", "Rock Gig", 2, 1000);
    add_event("play", "Stage Play", 1, 500);

    book("gig", "Alice", Tier.STANDARD);
    book("gig", "Bob", Tier.VIP);
    play_ticket = book("play", "Carol", Tier.STANDARD);

    try {
        book("play", "Dave", Tier.STANDARD);
    } except SoldOut {
        print("play is sold out");
    }

    cancel(play_ticket.id);

    print("gig revenue:", revenue("gig"));
    print("gig holders:", holders("gig"));
    print("play revenue:", revenue("play"));
    print("play holders:", holders("play"));
}
