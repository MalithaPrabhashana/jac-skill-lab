import from "@jac/runtime" { Link, useParams }
import from cards { Card, add_card, deck_cards }

def:pub DeckPage -> JsxPage {
    has cards_list: list[Card] = [],
        front: str = "",
        back: str = "",
        error: str = "";

    params = useParams();
    deckId = params["id"];

    can with entry { load(); }

    async def load {
        cards_list = await deck_cards(deckId);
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
        <Link to="/decks">All decks</Link>
        <ul>
            {[
                <li key={jid(c)}>{c.front + " = " + c.back}</li>
                for c in cards_list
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
