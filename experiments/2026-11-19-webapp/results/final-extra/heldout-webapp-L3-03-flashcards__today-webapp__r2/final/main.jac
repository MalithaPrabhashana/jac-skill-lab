"""Flashcards - Entry Point."""

import from cards {
    Deck, Card, DeckSummary,
    create_deck, list_decks, get_deck, add_card, deck_cards, delete_deck
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
