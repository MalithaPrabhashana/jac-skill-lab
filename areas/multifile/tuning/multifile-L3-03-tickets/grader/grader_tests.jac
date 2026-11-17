import os;
import from core.models { Tier, Event, Ticket }
import from core.errors { UnknownEvent, SoldOut, UnknownTicket }
import from store.state { reset }
import from services.events { add_event, get_event, seats_left }
import from services.booking { book, cancel }
import from reports { revenue, holders }
import from reports.sales { revenue as inner_revenue }

test "layout: impl annex and student tests exist" {
    assert os.path.isfile("core/models.impl.jac");
    assert os.path.isfile("tests/test_booking.jac");
    assert "return" not in open("core/models.jac").read();
}

test "errors are exceptions" {
    assert issubclass(UnknownEvent, Exception);
    assert issubclass(SoldOut, Exception);
    assert issubclass(UnknownTicket, Exception);
}

test "price_for doubles for VIP" {
    ev = Event(code="x", name="X", capacity=1, base_price=700);
    assert ev.price_for(Tier.STANDARD) == 700;
    assert ev.price_for(Tier.VIP) == 1400;
}

test "add and get event, re-adding replaces" {
    reset();
    add_event("e1", "One", 5, 100);
    add_event("e1", "Uno", 3, 200);
    ev = get_event("e1");
    assert ev.name == "Uno";
    assert seats_left("e1") == 3;
}

test "unknown event raises on get, seats and book" {
    reset();
    n = 0;
    try { get_event("nope"); } except UnknownEvent { n += 1; }
    try { seats_left("nope"); } except UnknownEvent { n += 1; }
    try { book("nope", "ann", Tier.STANDARD); } except UnknownEvent { n += 1; }
    assert n == 3;
}

test "booking prices by tier and takes seats" {
    reset();
    add_event("e1", "One", 3, 1000);
    t1 = book("e1", "ann", Tier.STANDARD);
    t2 = book("e1", "bob", Tier.VIP);
    assert t1.price == 1000;
    assert t2.price == 2000;
    assert t2.event_code == "e1";
    assert t2.holder == "bob";
    assert t2.tier == Tier.VIP;
    assert seats_left("e1") == 1;
}

test "ticket ids start at 1 after reset and increase" {
    reset();
    add_event("a", "A", 5, 1);
    add_event("b", "B", 5, 1);
    assert book("a", "x", Tier.STANDARD).id == 1;
    assert book("b", "y", Tier.STANDARD).id == 2;
    assert book("a", "z", Tier.STANDARD).id == 3;
    reset();
    add_event("a", "A", 5, 1);
    assert book("a", "x", Tier.STANDARD).id == 1;
}

test "sold out raises and books nothing" {
    reset();
    add_event("e1", "One", 1, 500);
    book("e1", "ann", Tier.STANDARD);
    raised = False;
    try { book("e1", "bob", Tier.VIP); } except SoldOut { raised = True; }
    assert raised;
    assert holders("e1") == ["ann"];
    assert revenue("e1") == 500;
}

test "cancel frees the seat and removes the ticket" {
    reset();
    add_event("e1", "One", 1, 500);
    t = book("e1", "ann", Tier.STANDARD);
    cancel(t.id);
    assert seats_left("e1") == 1;
    assert holders("e1") == [];
    t2 = book("e1", "bob", Tier.STANDARD);
    assert t2.holder == "bob";
}

test "cancel of unknown or already cancelled ticket raises" {
    reset();
    add_event("e1", "One", 2, 500);
    t = book("e1", "ann", Tier.STANDARD);
    cancel(t.id);
    n = 0;
    try { cancel(t.id); } except UnknownTicket { n += 1; }
    try { cancel(999); } except UnknownTicket { n += 1; }
    assert n == 2;
}

test "revenue and holders per event" {
    reset();
    add_event("a", "A", 5, 100);
    add_event("b", "B", 5, 300);
    book("a", "zed", Tier.STANDARD);
    book("a", "amy", Tier.VIP);
    book("a", "amy", Tier.STANDARD);
    book("b", "bob", Tier.STANDARD);
    assert revenue("a") == 400;
    assert revenue("b") == 300;
    assert holders("a") == ["amy", "amy", "zed"];
    assert holders("b") == ["bob"];
}

test "empty event reports zero" {
    reset();
    add_event("a", "A", 5, 100);
    assert revenue("a") == 0;
    assert holders("a") == [];
}

test "barrel re-exports the same function" {
    assert revenue is inner_revenue;
}
