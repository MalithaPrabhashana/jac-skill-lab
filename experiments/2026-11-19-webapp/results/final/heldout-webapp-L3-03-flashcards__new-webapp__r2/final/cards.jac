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

def deck_summary(d: Deck) -> DeckSummary {
    count = len([d -->][?:Card]);
    return DeckSummary(id=jid(d), name=d.name, cards=count);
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
    made = root ++> Deck(name=trimmed);
    return deck_summary(made);
}

def deck_name_key(d: Deck) -> str {
    return d.name.lower();
}

def:protect list_decks -> list[DeckSummary] {
    decks = [root -->][?:Deck];
    decks = sorted(decks, key=deck_name_key);
    return [deck_summary(d) for d in decks];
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
