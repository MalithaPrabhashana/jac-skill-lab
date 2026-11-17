import from core.models { Tier }
import from core.errors { SoldOut }
import from services.events { add_event, seats_left }
import from services.booking { book, cancel }
import from reports { revenue, holders }

with entry:__main__ {
    add_event("jazz", "Jazz Night", 2, 2500);
    add_event("film", "Film Club", 10, 800);
    book("jazz", "Ana", Tier.STANDARD);
    vip = book("jazz", "Ben", Tier.VIP);
    book("film", "Cara", Tier.STANDARD);
    try {
        book("jazz", "Dev", Tier.STANDARD);
    } except SoldOut as e {
        print(f"refused: {e}");
    }
    cancel(vip.id);
    print(f"jazz seats left: {seats_left('jazz')}");
    print(f"jazz revenue: {revenue('jazz')} holders: {holders('jazz')}");
}
