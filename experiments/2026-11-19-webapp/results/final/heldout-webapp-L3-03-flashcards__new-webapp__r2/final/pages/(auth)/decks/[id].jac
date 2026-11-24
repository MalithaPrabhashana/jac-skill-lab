import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from cards { Card, add_card, deck_cards }

def:pub DeckPage -> JsxPage {
    has cardList: list[Card] = [],
        front: str = "",
        back: str = "",
        error: str = "";

    params = useParams();
    deckId = params["id"];
    nav = useNavigate();

    can with entry { load(); }

    async def load {
        cardList = await deck_cards(deckId);
    }

    async def submit(e: FormEvent) {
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

    def logOut {
        jacLogout();
        nav("/login");
    }

    <div>
        <button onClick={lambda { logOut(); }}>Log out</button>
        <Link to="/decks">All decks</Link>
        <ul>
            {[
                <li key={jid(c)}>{c.front + " = " + c.back}</li>
                for c in cardList
            ]}
        </ul>
        <form onSubmit={submit}>
            <input placeholder="Front" value={front}
                onChange={lambda (e: ChangeEvent) { front = e.target.value; }}/>
            <input placeholder="Back" value={back}
                onChange={lambda (e: ChangeEvent) { back = e.target.value; }}/>
            <button type="submit">Add card</button>
        </form>
        {error and <p>{error}</p>}
    </div>
}
