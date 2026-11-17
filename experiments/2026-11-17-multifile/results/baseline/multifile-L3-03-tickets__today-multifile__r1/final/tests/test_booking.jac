import store.state as state;
import services.events as events_svc;
import services.booking as booking;
import core.errors as errors;
import from core.models { Tier }

test "booking assigns sequential ids and prices" {
    state.reset();
    events_svc.add_event("E1", "Concert", 2, 1000);
    t1 = booking.book("E1", "Alice", Tier.STANDARD);
    t2 = booking.book("E1", "Bob", Tier.VIP);
    assert t1.id == 1;
    assert t2.id == 2;
    assert t1.price == 1000;
    assert t2.price == 2000;
}

test "booking raises sold out when capacity exhausted" {
    state.reset();
    events_svc.add_event("E2", "Play", 1, 500);
    booking.book("E2", "Alice", Tier.STANDARD);
    raised: bool = False;
    try {
        booking.book("E2", "Bob", Tier.STANDARD);
    } except errors.SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees seat and errors on unknown ticket" {
    state.reset();
    events_svc.add_event("E3", "Show", 1, 300);
    t = booking.book("E3", "Alice", Tier.STANDARD);
    booking.cancel(t.id);
    assert events_svc.seats_left("E3") == 1;
    raised: bool = False;
    try {
        booking.cancel(t.id);
    } except errors.UnknownTicket {
        raised = True;
    }
    assert raised;
}
