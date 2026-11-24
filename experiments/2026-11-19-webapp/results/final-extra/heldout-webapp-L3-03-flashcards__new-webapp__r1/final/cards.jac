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

def _deck_sort_key(d: Deck) -> str {
    return d.name.lower();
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
    return DeckSummary(id=jid(deck), name=deck.name, cards=0);
}

def:protect list_decks -> list[DeckSummary] {
    decks = [root -->][?:Deck];
    decks = sorted(decks, key=_deck_sort_key);
    return [DeckSummary(id=jid(d), name=d.name, cards=len([d -->][?:Card])) for d in decks];
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return DeckSummary(id=jid(d), name=d.name, cards=len([d -->][?:Card]));
        }
    }
    return None;
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    front_t = front.strip();
    back_t = back.strip();
    if not front_t or not back_t {
        return None;
    }
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return d ++> Card(front=front_t, back=back_t);
        }
    }
    return None;
}

def:protect deck_cards(deck_id: str) -> list[Card] {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return [d -->][?:Card];
        }
    }
    return [];
}

def:protect delete_deck(deck_id: str) -> bool {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            for c in [d -->][?:Card] {
                del c;
            }
            del d;
            return True;
        }
    }
    return False;
}
