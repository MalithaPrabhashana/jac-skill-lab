import from core.models { Tier }
import from core.errors { SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event }
import from services.booking { book, cancel }

test "booking a seat creates a priced ticket" {
    reset();
    add_event("CONCERT", "Autumn Concert", 2, 1000);
    ticket = book("CONCERT", "Alice", Tier.STANDARD);
    assert ticket.id == 1;
    assert ticket.price == 1000;
    vip = book("CONCERT", "Bob", Tier.VIP);
    assert vip.price == 2000;
}

test "booking past capacity raises SoldOut" {
    reset();
    add_event("CONCERT", "Autumn Concert", 1, 1000);
    book("CONCERT", "Alice", Tier.STANDARD);
    raised = False;
    try {
        book("CONCERT", "Bob", Tier.STANDARD);
    } except SoldOut {
        raised = True;
    }
    assert raised;
}

test "cancelling a ticket frees the seat" {
    reset();
    add_event("CONCERT", "Autumn Concert", 1, 1000);
    ticket = book("CONCERT", "Alice", Tier.STANDARD);
    cancel(ticket.id);
    again = book("CONCERT", "Bob", Tier.STANDARD);
    assert again.holder == "Bob";

    raised = False;
    try {
        cancel(999);
    } except UnknownTicket {
        raised = True;
    }
    assert raised;
}
