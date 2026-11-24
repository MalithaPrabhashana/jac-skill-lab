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

def find_deck(deck_id: str) -> Deck | None {
    for d in [root -->][?:Deck] {
        if jid(d) == deck_id {
            return d;
        }
    }
    return None;
}

def summary(d: Deck) -> DeckSummary {
    return DeckSummary(id=jid(d), name=d.name, cards=len([d -->][?:Card]));
}

def:protect create_deck(name: str) -> DeckSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    for d in [root -->][?:Deck] {
        if d.name.lower() == clean.lower() {
            return None;
        }
    }
    return summary(root ++> Deck(name=clean));
}

def:protect list_decks -> list[DeckSummary] {
    decks = sorted([root -->][?:Deck], key=lambda (d: Deck) -> str { d.name.lower(); });
    return [summary(d) for d in decks];
}

def:protect get_deck(deck_id: str) -> DeckSummary | None {
    d = find_deck(deck_id);
    return summary(d) if d is not None else None;
}

def:protect add_card(deck_id: str, front: str, back: str) -> Card | None {
    d = find_deck(deck_id);
    if d is None or front.strip() == "" or back.strip() == "" {
        return None;
    }
    return d ++> Card(front=front.strip(), back=back.strip());
}

def:protect deck_cards(deck_id: str) -> list[Card] {
    d = find_deck(deck_id);
    return [d -->][?:Card] if d is not None else [];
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
