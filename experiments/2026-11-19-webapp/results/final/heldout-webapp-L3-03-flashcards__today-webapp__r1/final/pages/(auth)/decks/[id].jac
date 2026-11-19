import from "@jac/runtime" { Link, useParams }
import from cards { Card, add_card, deck_cards }

def:pub DeckPage -> JsxPage {
    has cards: list[Card] = [];
    has front: str = "";
    has back: str = "";
    has error_msg: str = "";
    has loaded_id: str = "";

    params = useParams();
    deck_id = params["id"];

    async def load_cards {
        result: list[Card] = [];
        result = await deck_cards(deck_id);
        cards = result;
    }

    can with entry {
        if deck_id and loaded_id != deck_id {
            loaded_id = deck_id;
            load_cards();
        }
    }

    def handle_front_change(e: ChangeEvent) {
        front = e.target.value;
    }

    def handle_back_change(e: ChangeEvent) {
        back = e.target.value;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        result: Card | None = None;
        result = await add_card(deck_id, front, back);
        if result is None {
            error_msg = "Could not add card";
        } else {
            error_msg = "";
            front = "";
            back = "";
            await load_cards();
        }
    }

    <div>
        <Link to="/decks">All decks</Link>
        {error_msg and <p>{error_msg}</p>}
        <ul>
            {[<li key={jid(c)}>{f"{c.front} = {c.back}"}</li> for c in cards]}
        </ul>
        <form onSubmit={handle_submit}>
            <input placeholder="Front" value={front} onChange={handle_front_change} />
            <input placeholder="Back" value={back} onChange={handle_back_change} />
            <button type="submit">Add card</button>
        </form>
    </div>
}
