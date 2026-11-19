"""Flashcards server API.

Decks hang off the signed-in user's root and cards hang off their deck, so
`root`-scoped queries give every caller only their own data.
"""

import from jaclang { JacRuntime as Jac }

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

def deck_summary(d: Deck) -> DeckSummary {
    return DeckSummary(id=jid(d), name=d.name, cards=len([d-->][?:Card]));
}

def:protect create_deck(name: str) -> DeckSummary | None {
    trimmed = name.strip();
    if trimmed == "" {
        return None;
    }
    for d in [root-->][?:Deck] {
        if d.name.lower() == trimmed.lower() {
            return None;
        }
    }
    deck = root ++> Deck(name=trimmed);
    return deck_summary(deck);
}

def:protect list_decks -> list[DeckSummary] {
    summaries = [deck_summary(d) for d in [root-->][?:Deck]];
    summaries.sort(key=lambda (s: DeckSummary) { s.name.lower(); });
    return summaries;
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    for d in [root-->][?:Deck] {
        if jid(d) == deck_id {
            return deck_summary(d);
        }
    }
    return None;
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    front_trimmed = front.strip();
    back_trimmed = back.strip();
    if front_trimmed == "" or back_trimmed == "" {
        return None;
    }
    for d in [root-->][?:Deck] {
        if jid(d) == deck_id {
            return d ++> Card(front=front_trimmed, back=back_trimmed);
        }
    }
    return None;
}

def:protect deck_cards(deck_id: str) -> list[Card] {
    for d in [root-->][?:Deck] {
        if jid(d) == deck_id {
            return [d-->][?:Card];
        }
    }
    return [];
}

def:protect delete_deck(deck_id: str) -> bool {
    for d in [root-->][?:Deck] {
        if jid(d) == deck_id {
            cards = [d-->][?:Card];
            if cards {
                Jac.destroy(cards);
            }
            Jac.destroy(d);
            return True;
        }
    }
    return False;
}
