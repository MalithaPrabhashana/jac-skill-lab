import from "@jac/runtime" { Link, useParams }
import from cards { Card, DeckSummary, get_deck, deck_cards, add_card }

def:pub DeckPage -> JsxPage {
    has deck: DeckSummary | None = None,
        cards: list[Card] = [],
        front: str = "",
        back: str = "";

    params = useParams();
    deck_id: str = params["id"];

    can with entry {
        load();
    }

    async def load {
        deck = await get_deck(deck_id);
        cards = await deck_cards(deck_id);
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        await add_card(deck_id, front, back);
        front = "";
        back = "";
        await load();
    }

    <div>
        <Link to="/decks">All decks</Link>
        <h1>{deck.name if deck else ""}</h1>
        <form onSubmit={add}>
            <input
                value={front}
                placeholder="Front"
                onChange={lambda (e: ChangeEvent) { front = e.target.value; }}
            />
            <input
                value={back}
                placeholder="Back"
                onChange={lambda (e: ChangeEvent) { back = e.target.value; }}
            />
            <button type="submit">Add card</button>
        </form>
        <ul>
            {[<li key={jid(c)}>{c.front} = {c.back}</li> for c in cards]}
        </ul>
    </div>
}
