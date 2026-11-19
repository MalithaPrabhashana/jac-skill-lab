import from "react" { useEffect }
import from "@jac/runtime" { Link, useParams }
import from ....cards { Card, add_card, deck_cards }

def:pub DeckDetailPage -> JsxPage {
    has cards: list[Card] = [],
        front: str = "",
        back: str = "",
        error: str = "";

    params = useParams();
    deckId = params["id"];

    async def refresh {
        result: list[Card] = [];
        result = await deck_cards(deckId);
        cards = result;
    }

    def startRefresh {
        refresh();
    }

    useEffect(
        lambda {
            startRefresh();
        },
        [deckId]
    );

    async def handleAddCard {
        created: Card | None = None;
        created = await add_card(deckId, front, back);
        if created is None {
            error = "Could not add card";
        } else {
            error = "";
            front = "";
            back = "";
            await refresh();
        }
    }

    if not deckId {
        return <p>Not found</p>;
    }

    return <div>
        <Link to="/decks">All decks</Link>
        <ul>
            {[
                <li key={jid(c)}>{f"{c.front} = {c.back}"}</li> for c in cards
            ]}
        </ul>
        <div>
            <input
                placeholder="Front"
                value={front}
                onChange={lambda (e: any) { front = e.target.value; }}
            />
            <input
                placeholder="Back"
                value={back}
                onChange={lambda (e: any) { back = e.target.value; }}
            />
            <button type="button" onClick={handleAddCard}>Add card</button>
        </div>
        <p>{error}</p>
    </div>;
}
