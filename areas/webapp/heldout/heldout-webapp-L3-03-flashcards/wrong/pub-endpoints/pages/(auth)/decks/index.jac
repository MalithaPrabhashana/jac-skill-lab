import from "@jac/runtime" { Link }
import from cards { DeckSummary, create_deck, list_decks }

def:pub DecksPage -> JsxPage {
    has decks: list[DeckSummary] = [],
        name: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        decks = await list_decks();
    }

    async def create(e: FormEvent) {
        e.preventDefault();
        made: DeckSummary | None = None;
        made = await create_deck(name);
        if made is None {
            error = "Could not create deck";
            return;
        }
        error = "";
        name = "";
        await load();
    }

    <div>
        <h1>My decks</h1>
        <form onSubmit={create}>
            <input
                value={name}
                placeholder="Deck name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <button type="submit">Create deck</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[
                <li key={d.id}><Link to={f"/decks/{d.id}"}>{d.name} ({d.cards})</Link></li>
                for d in decks
            ]}
        </ul>
    </div>
}
