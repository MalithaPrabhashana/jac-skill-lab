import from cards { get_deck, add_card, deck_cards, DeckSummary, Card }
import from "@jac/runtime" { Link, useParams, useNavigate, jacIsLoggedIn, jacLogout }

def:pub DeckPage -> JsxPage {
    has deck: DeckSummary | None = None,
        cards: list[Card] = [],
        front: str = "",
        back: str = "",
        error: str = "";

    params = useParams();
    deckId = params["id"];
    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        deck = await get_deck(deckId);
        cards = await deck_cards(deckId);
    }

    async def create(e: FormEvent) {
        e.preventDefault();
        made: Card | None = None;
        made = await add_card(deckId, front, back);
        if made is None {
            error = "Could not add card";
            return;
        }
        error = "";
        front = "";
        back = "";
        await load();
    }

    <div>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
        <Link to="/decks">All decks</Link>
        {deck and <h1>{deck.name}</h1>}
        <ul>
            {[
                <li key={jid(c)}>{c.front} = {c.back}</li>
                for c in cards
            ]}
        </ul>
        <form onSubmit={create}>
            <input placeholder="Front" value={front}
                onChange={lambda (e: ChangeEvent) { front = e.target.value; }}/>
            <input placeholder="Back" value={back}
                onChange={lambda (e: ChangeEvent) { back = e.target.value; }}/>
            <button type="submit">Add card</button>
        </form>
        {error and <p>{error}</p>}
    </div>
}
