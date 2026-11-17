import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event }
import from services.booking { book, cancel }
import from reports { revenue, holders }
import store.state;

with entry:__main__ {
    store.state.reset();
    add_event("rock1", "Rock Night", 2, 1000);
    add_event("jazz1", "Jazz Evening", 3, 1500);

    book("rock1", "Alice", Tier.STANDARD);
    book("rock1", "Bob", Tier.VIP);
    book("jazz1", "Carol", Tier.STANDARD);

    try {
        book("rock1", "Dave", Tier.STANDARD);
    } except SoldOut as e {
        print("Sold out:", e);
    }

    t = book("jazz1", "Erin", Tier.STANDARD);
    cancel(t.id);

    print("Rock revenue:", revenue("rock1"));
    print("Rock holders:", holders("rock1"));
    print("Jazz revenue:", revenue("jazz1"));
    print("Jazz holders:", holders("jazz1"));
}
