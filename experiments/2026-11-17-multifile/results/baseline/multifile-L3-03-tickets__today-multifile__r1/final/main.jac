import services.events as events_svc;
import services.booking as booking;
import store.state as state;
import core.errors as errors;
import from core.models { Tier }
import from reports { revenue, holders }

with entry:__main__ {
    state.reset();
    events_svc.add_event("CONCERT", "Autumn Concert", 2, 1000);
    events_svc.add_event("PLAY", "Winter Play", 1, 500);

    booking.book("CONCERT", "Alice", Tier.STANDARD);
    booking.book("CONCERT", "Bob", Tier.VIP);
    carol_ticket = booking.book("PLAY", "Carol", Tier.STANDARD);

    try {
        booking.book("PLAY", "Dave", Tier.STANDARD);
    } except errors.SoldOut {
        print("PLAY is sold out, Dave could not book a ticket");
    }

    booking.cancel(carol_ticket.id);

    print(f"CONCERT revenue: {revenue('CONCERT')}");
    print(f"CONCERT holders: {holders('CONCERT')}");
    print(f"PLAY revenue: {revenue('PLAY')}");
    print(f"PLAY holders: {holders('PLAY')}");
}
