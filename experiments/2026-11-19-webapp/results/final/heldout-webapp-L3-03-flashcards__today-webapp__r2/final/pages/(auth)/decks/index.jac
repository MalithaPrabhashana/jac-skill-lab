import from "react" { useEffect }
import from "@jac/runtime" { Link }
import from ....cards { DeckSummary, create_deck, list_decks }

def:pub DecksPage -> JsxPage {
    has decks: list[DeckSummary] = [],
        deckName: str = "",
        error: str = "";

    async def refresh {
        result: list[DeckSummary] = [];
        result = await list_decks();
        decks = result;
    }

    def startRefresh {
        refresh();
    }

    useEffect(
        lambda {
            startRefresh();
        },
        []
    );

    async def handleCreate {
        created: DeckSummary | None = None;
        created = await create_deck(deckName);
        if created is None {
            error = "Could not create deck";
        } else {
            error = "";
            deckName = "";
            await refresh();
        }
    }

    return <div>
        <div>
            <input
                placeholder="Deck name"
                value={deckName}
                onChange={lambda (e: any) { deckName = e.target.value; }}
            />
            <button type="button" onClick={handleCreate}>Create deck</button>
        </div>
        <p>{error}</p>
        <ul>
            {[
                <li key={d.id}>
                    <Link to={f"/decks/{d.id}"}>{f"{d.name} ({d.cards})"}</Link>
                </li> for d in decks
            ]}
        </ul>
    </div>;
}
