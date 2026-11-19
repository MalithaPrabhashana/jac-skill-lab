"""Flashcards - Entry Point.

Combines the server-side deck/card API with the file-based client routes
under pages/.
"""

import from .cards {
    Deck, Card, DeckSummary,
    create_deck, list_decks, get_deck, add_card, deck_cards, delete_deck,
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
