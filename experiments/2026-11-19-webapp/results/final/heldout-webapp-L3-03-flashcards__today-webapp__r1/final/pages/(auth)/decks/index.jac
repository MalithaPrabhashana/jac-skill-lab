import from "@jac/runtime" { Link }
import from cards { DeckSummary, create_deck, list_decks }

def:pub DecksPage -> JsxPage {
    has decks: list[DeckSummary] = [];
    has deck_name: str = "";
    has error_msg: str = "";
    has loaded: bool = False;

    async def load_decks {
        result: list[DeckSummary] = [];
        result = await list_decks();
        decks = result;
    }

    can with entry {
        if not loaded {
            loaded = True;
            load_decks();
        }
    }

    def handle_name_change(e: ChangeEvent) {
        deck_name = e.target.value;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        result: DeckSummary | None = None;
        result = await create_deck(deck_name);
        if result is None {
            error_msg = "Could not create deck";
        } else {
            error_msg = "";
            deck_name = "";
            await load_decks();
        }
    }

    <div>
        <form onSubmit={handle_submit}>
            <input placeholder="Deck name" value={deck_name} onChange={handle_name_change} />
            <button type="submit">Create deck</button>
        </form>
        {error_msg and <p>{error_msg}</p>}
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
