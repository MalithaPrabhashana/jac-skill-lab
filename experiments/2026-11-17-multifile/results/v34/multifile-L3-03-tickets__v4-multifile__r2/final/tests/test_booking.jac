import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket, UnknownEvent }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }

test "booking a ticket records holder and price" {
    reset();
    add_event("GIG", "Indie Gig", 2, 1000);
    ticket = book("GIG", "Alice", Tier.STANDARD);
    assert ticket.id == 1;
    assert ticket.price == 1000;
    assert ticket.holder == "Alice";
}

test "booking past capacity raises SoldOut" {
    reset();
    add_event("GIG", "Indie Gig", 1, 1000);
    book("GIG", "Alice", Tier.STANDARD);
    raised = False;
    try {
        book("GIG", "Bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancel frees a seat and unknown id raises" {
    reset();
    add_event("GIG", "Indie Gig", 1, 1000);
    ticket = book("GIG", "Alice", Tier.STANDARD);
    cancel(ticket.id);
    second = book("GIG", "Bob", Tier.STANDARD);
    assert second.holder == "Bob";

    raised = False;
    try {
        cancel(999);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}

test "booking unknown event raises UnknownEvent" {
    reset();
    raised = False;
    try {
        book("NOPE", "Alice", Tier.STANDARD);
    } except UnknownEvent {
        raised = True;
    }
    assert raised;
}
