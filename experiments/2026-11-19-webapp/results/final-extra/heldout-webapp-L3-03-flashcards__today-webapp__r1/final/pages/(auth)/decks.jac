import from "@jac/runtime" { Link }
import from ...cards { DeckSummary, create_deck, list_decks }
import from ..logout_button { LogoutButton }

def:pub DecksPage -> JsxPage {
    has decks: list[DeckSummary] = [],
        deck_name: str = "",
        error_msg: str = "";

    can with entry {
        load_decks();
    }

    async def load_decks {
        result: list[DeckSummary] | None = None;
        result = await list_decks();
        if result is not None {
            decks = result;
        }
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        created: DeckSummary | None = None;
        created = await create_deck(deck_name);
        if created is None {
            error_msg = "Could not create deck";
        } else {
            error_msg = "";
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
        <p>{error_msg}</p>
        <ul>
            {[
                <li key={d.id}>
                    <Link to={f"/decks/{d.id}"}>{f"{d.name} ({d.cards})"}</Link>
                </li>
                for d in decks
            ]}
        </ul>
    </div>
}
