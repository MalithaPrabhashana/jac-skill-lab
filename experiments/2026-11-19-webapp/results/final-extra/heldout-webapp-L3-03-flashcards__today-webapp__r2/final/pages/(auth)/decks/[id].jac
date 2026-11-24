import from "@jac/runtime" { Link, useParams }
import from cards { Card, add_card, deck_cards }
import from components.LogoutButton { LogoutButton }

def:pub DeckDetailPage -> JsxPage {
    has cardsList: list[Card] = [],
        front: str = "",
        back: str = "",
        error: str = "";

    params = useParams();
    deckId = params["id"];

    async def load_cards {
        cardsList = await deck_cards(deckId);
    }

    can with entry {
        load_cards();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        result: Card | None = None;
        result = await add_card(deckId, front, back);
        if result is None {
            error = "Could not add card";
        } else {
            error = "";
            front = "";
            back = "";
            await load_cards();
        }
    }

    <div>
        <LogoutButton />
        <Link to="/decks">All decks</Link>
        <ul>{[<li key={jid(c)}>{f"{c.front} = {c.back}"}</li> for c in cardsList]}</ul>
        <form onSubmit={handle_submit}>
            <input
                type="text"
                placeholder="Front"
                value={front}
                onChange={lambda (e: ChangeEvent) { front = e.target.value; }}
            />
            <input
                type="text"
                placeholder="Back"
                value={back}
                onChange={lambda (e: ChangeEvent) { back = e.target.value; }}
            />
            <button type="submit">Add card</button>
        </form>
        {error and <p>{error}</p>}
    </div>
}
