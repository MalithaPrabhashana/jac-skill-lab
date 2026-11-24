import from "@jac/runtime" { Link }
import from cards { DeckSummary, create_deck, list_decks }
import from components.LogoutButton { LogoutButton }

def:pub DecksPage -> JsxPage {
    has decks: list[DeckSummary] = [],
        deck_name: str = "",
        error: str = "";

    async def load_decks {
        decks = await list_decks();
    }

    can with entry {
        load_decks();
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        result: DeckSummary | None = None;
        result = await create_deck(deck_name);
        if result is None {
            error = "Could not create deck";
        } else {
            error = "";
            deck_name = "";
            await load_decks();
        }
    }

    <div>
        <LogoutButton />
        <form onSubmit={handle_submit}>
            <input
                type="text"
                placeholder="Deck name"
                value={deck_name}
                onChange={lambda (e: ChangeEvent) { deck_name = e.target.value; }}
            />
            <button type="submit">Create deck</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={d.id}>
                    <Link to={f"/decks/{d.id}"}>{f"{d.name} ({d.cards})"}</Link>
                </li> for d in decks
            ]}
        </ul>
    </div>
}
