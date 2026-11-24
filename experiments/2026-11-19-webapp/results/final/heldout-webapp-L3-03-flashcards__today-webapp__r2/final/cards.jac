"""Server API for the flashcards app: per-user decks and cards."""

node Deck {
    has name: str;
}

node Card {
    has front: str;
    has back: str;
}

obj DeckSummary {
    has id: str;
    has name: str;
    has cards: int;
}

def _find_deck(deck_id: str) -> Deck | None {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return d;
        }
    }
    return None;
}

def _summarize(d: Deck) -> DeckSummary {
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
    return _summarize(deck);
}

def:protect list_decks -> list[DeckSummary] {
    summaries = [_summarize(d) for d in [root -->][?:Deck]];
    summaries.sort(key=lambda (s: DeckSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    deck = _find_deck(deck_id);
    if deck is None {
        return None;
    }
    return _summarize(deck);
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    deck = _find_deck(deck_id);
    if deck is None {
        return None;
    }
    trimmed_front = front.strip();
    trimmed_back = back.strip();
    if trimmed_front == "" or trimmed_back == "" {
        return None;
    }
    return deck ++> Card(front=trimmed_front, back=trimmed_back);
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
