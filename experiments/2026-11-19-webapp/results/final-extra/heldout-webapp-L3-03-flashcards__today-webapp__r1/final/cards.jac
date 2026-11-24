"""Flashcards - Server-Side Data Layer.

Each user's decks are attached directly to their own `root`, and each deck's
cards are attached to that deck. Every endpoint is `def:protect`, so callers
without a session get 401 and each caller only ever sees their own graph.
"""

node Deck {
    has name: str;
}

node Card {
    has front: str,
        back: str;
}

obj DeckSummary {
    has id: str,
        name: str,
        cards: int;
}

def _find_deck(deck_id: str) -> Deck | None {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return d;
        }
    }
    return None;
}

def _to_summary(d: Deck) -> DeckSummary {
    return DeckSummary(id=jid(d), name=d.name, cards=len([d -->][?:Card]));
}

def:protect create_deck(name: str) -> DeckSummary | None {
    trimmed = name.strip();
    if trimmed == "" {
        return None;
    }
    for d in [root -->][?:Deck] {
        if d.name.lower() == trimmed.lower() {
            return None;
        }
    }
    deck = root ++> Deck(name=trimmed);
    return _to_summary(deck);
}

def:protect list_decks -> list[DeckSummary] {
    summaries = [_to_summary(d) for d in [root -->][?:Deck]];
    summaries.sort(key=lambda (s: DeckSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    deck = _find_deck(deck_id);
    if deck is None {
        return None;
    }
    return _to_summary(deck);
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    f = front.strip();
    b = back.strip();
    if f == "" or b == "" {
        return None;
    }
    deck = _find_deck(deck_id);
    if deck is None {
        return None;
    }
    return deck ++> Card(front=f, back=b);
}

def:protect deck_cards(deck_id: str) -> list[Card] {
    deck = _find_deck(deck_id);
    if deck is None {
        return [];
    }
    return [deck -->][?:Card];
}

def:protect delete_deck(deck_id: str) -> bool {
    deck = _find_deck(deck_id);
    if deck is None {
        return False;
    }
    for c in [deck -->][?:Card] {
        del c;
    }
    del deck;
    return True;
}
