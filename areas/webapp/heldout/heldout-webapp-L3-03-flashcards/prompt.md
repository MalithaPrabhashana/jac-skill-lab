Build a flashcards web app in Jac where each user signs up, logs in, and keeps their own decks of question-and-answer cards.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed.

Contract (hidden tests write
`import from cards { Deck, Card, DeckSummary, create_deck, list_decks, get_deck, add_card, deck_cards, delete_deck }`,
call the functions directly, and also call them over HTTP as different logged-in users):

- `cards.jac` at the project root holds the server API. Every function below is an authenticated
  endpoint: a caller who is not logged in gets HTTP 401, and each logged-in user works only on their
  own `root`, so one user can never see, change or delete another user's decks or cards.
  - `node Deck` with field `name: str`; decks are attached to the user's `root`.
  - `node Card` with fields `front: str` and `back: str`; each card is attached to its deck (not to
    `root`).
  - `obj DeckSummary` with fields `id: str` (the deck's `jid`), `name: str` and `cards: int` (how many
    cards the deck holds).
  - `create_deck(name: str) -> DeckSummary | None`: the name is trimmed. Returns `None`, and creates
    nothing, if it is empty or if the user already has a deck with that name ignoring case.
    Otherwise attaches a new `Deck` and returns its summary.
  - `list_decks() -> list[DeckSummary]`: the user's decks, sorted by name ignoring case.
  - `get_deck(deck_id: str) -> DeckSummary | None`: the summary of the user's deck with that id, or
    `None`.
  - `add_card(deck_id: str, front: str, back: str) -> Card | None`: both sides are trimmed. Returns
    `None`, and adds nothing, if either side is then empty or the user has no deck with that id.
    Otherwise attaches a new `Card` to the deck and returns it.
  - `deck_cards(deck_id: str) -> list[Card]`: the deck's cards in the order they were added; `[]`
    for an unknown deck.
  - `delete_deck(deck_id: str) -> bool`: deletes the deck and all its cards and returns `True`;
    returns `False` if the user has no deck with that id.
- `main.jac` imports the server API and exports the client `def:pub app`. The client uses file-based
  routing in `pages/`.
- Pages:
  - `/login`: a text input with placeholder `Username`, a password input with placeholder
    `Password`, and two buttons, `Log in` and `Sign up`. `Sign up` creates the account with that
    username and password, logs in, and goes to `/decks`. `Log in` logs in and goes to `/decks`; if
    the login fails it stays and shows the text `Login failed`.
  - `/decks` and `/decks/<id>` need a logged-in user: a visitor who is not logged in is sent to
    `/login`. `/` sends the visitor on to `/decks`.
  - `/decks`: a form with an input with placeholder `Deck name` and a submit button labelled
    `Create deck`. When `create_deck` returns `None` the page shows `Could not create deck`;
    otherwise the input clears and the list refreshes without a page reload. Each deck is shown as a
    link to `/decks/<id>` whose text is exactly `<name> (<cards>)`, for example `Spanish (3)`.
  - `/decks/<id>`: a link `All decks` back to `/decks`, the deck's cards, one line each showing
    `<front> = <back>` (for example `hola = hello`), and a form with inputs with placeholders `Front`
    and `Back` and a submit button labelled `Add card` that adds a card and refreshes the list.
  - Every page while a user is logged in shows a `Log out` button that logs out and goes to `/login`.

No top-level code may run when another file imports any of these modules.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
