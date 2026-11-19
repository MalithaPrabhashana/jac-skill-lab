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

def deck_summary(d: Deck) -> DeckSummary {
    return DeckSummary(id=jid(d), name=d.name, cards=len([d -->][?:Card]));
}

def find_deck(deck_id: str) -> Deck | None {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return d;
        }
    }
    return None;
}

def:protect create_deck(name: str) -> DeckSummary | None {
    trimmed = name.strip();
    if not trimmed {
        return None;
    }
    for d in [root -->][?:Deck] {
        if d.name.lower() == trimmed.lower() {
            return None;
        }
    }
    deck = root ++> Deck(name=trimmed);
    return deck_summary(deck);
}

def:protect list_decks -> list[DeckSummary] {
    decks = [root -->][?:Deck];
    summaries = [deck_summary(d) for d in decks];
    summaries.sort(key=lambda (s: DeckSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    d = find_deck(deck_id);
    if d is None {
        return None;
    }
    return deck_summary(d);
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    d = find_deck(deck_id);
    if d is None {
        return None;
    }
    trimmed_front = front.strip();
    trimmed_back = back.strip();
    if not trimmed_front or not trimmed_back {
        return None;
    }
    return d ++> Card(front=trimmed_front, back=trimmed_back);
}

def:protect deck_cards(deck_id: str) -> list[Card] {
    d = find_deck(deck_id);
    if d is None {
        return [];
    }
    return [d -->][?:Card];
}

def:protect delete_deck(deck_id: str) -> bool {
    d = find_deck(deck_id);
    if d is None {
        return False;
    }
    for c in [d -->][?:Card] {
        del c;
    }
    del d;
    return True;
}
