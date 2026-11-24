import from "@jac/runtime" { Link, useParams }
import from ....cards { Card, add_card, deck_cards }
import from ...logout_button { LogoutButton }

def:pub DeckDetailPage -> JsxPage {
    params = useParams();
    deck_id = params["id"];

    has cards: list[Card] = [],
        front: str = "",
        back: str = "";

    can with entry {
        load_cards();
    }

    async def load_cards {
        if not deck_id {
            return;
        }
        result: list[Card] | None = None;
        result = await deck_cards(deck_id);
        if result is not None {
            cards = result;
        }
    }

    async def handle_submit(e: FormEvent) -> None {
        e.preventDefault();
        if not deck_id {
            return;
        }
        created: Card | None = None;
        created = await add_card(deck_id, front, back);
        if created is not None {
            front = "";
            back = "";
            await load_cards();
        }
    }

    if not deck_id {
        return <p>Not found</p>;
    }

    <div>
        <LogoutButton />
        <Link to="/decks">All decks</Link>
        <ul>
            {[
                <li key={jid(c)}>{f"{c.front} = {c.back}"}</li>
                for c in cards
            ]}
        </ul>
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
    </div>
}
