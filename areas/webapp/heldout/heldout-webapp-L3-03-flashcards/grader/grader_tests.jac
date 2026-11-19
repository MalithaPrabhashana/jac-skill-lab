import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from cards {
    Deck, Card, DeckSummary, create_deck, list_decks, get_deck, add_card, deck_cards, delete_deck
}

def call(client: JacTestClient, name: str, body: dict[str, str]) -> any {
    resp = client.post(f"/function/{name}", json=body);
    assert resp.status_code == 200;
    return resp.json()["data"]["result"];
}

def new_deck(name: str) -> DeckSummary {
    s = create_deck(name);
    if s is None {
        raise AssertionError(f"create_deck({name!r}) returned None");
    }
    return s;
}

def new_card(deck_id: str, front: str, back: str) -> Card {
    c = add_card(deck_id, front, back);
    if c is None {
        raise AssertionError("add_card returned None");
    }
    return c;
}

test "create_deck trims the name and returns a summary" {
    s = new_deck("  Spanish  ");
    assert s.name == "Spanish" and s.cards == 0;
    decks = [d for d in [root -->][?:Deck] if d.name == "Spanish"];
    assert len(decks) == 1;
    assert s.id == jid(decks[0]);
}

test "create_deck rejects blank and duplicate names" {
    before = len([root -->][?:Deck]);
    assert create_deck("   ") is None;
    assert create_deck("Kanji") is not None;
    assert create_deck("kanji") is None;
    assert create_deck(" KANJI ") is None;
    assert len([root -->][?:Deck]) == before + 1;
}

test "list_decks sorts by name ignoring case and counts cards" {
    b = new_deck("beta-deck");
    a = new_deck("Alpha-deck");
    add_card(b.id, "q1", "a1");
    add_card(b.id, "q2", "a2");
    got = [d for d in list_decks() if d.name in ["Alpha-deck", "beta-deck"]];
    assert [d.name for d in got] == ["Alpha-deck", "beta-deck"];
    assert [d.cards for d in got] == [0, 2];
    assert got[0].id == a.id;
}

test "get_deck finds a deck by id and returns None for unknown ids" {
    s = new_deck("Geo");
    got = get_deck(s.id);
    if got is None {
        raise AssertionError("get_deck returned None for a real deck");
    }
    assert got.name == "Geo" and got.id == s.id;
    assert get_deck("not-a-deck") is None;
}

test "add_card attaches a trimmed card to the deck, not to root" {
    s = new_deck("Bio");
    c = new_card(s.id, " cell ", " unit of life ");
    assert isinstance(c, Card);
    assert c.front == "cell" and c.back == "unit of life";
    deck = [d for d in [root -->][?:Deck] if d.name == "Bio"][0];
    assert [x.front for x in [deck -->][?:Card]] == ["cell"];
    assert len([x for x in [root -->][?:Card] if x.front == "cell"]) == 0;
}

test "add_card rejects blank sides and unknown decks" {
    s = new_deck("Chem");
    assert add_card(s.id, "  ", "x") is None;
    assert add_card(s.id, "x", "") is None;
    assert add_card("not-a-deck", "x", "y") is None;
    assert deck_cards(s.id) == [];
}

test "deck_cards lists cards in the order they were added" {
    s = new_deck("Order");
    add_card(s.id, "one", "1");
    add_card(s.id, "two", "2");
    add_card(s.id, "three", "3");
    assert [c.front for c in deck_cards(s.id)] == ["one", "two", "three"];
    assert deck_cards("not-a-deck") == [];
}

test "delete_deck removes the deck and its cards" {
    s = new_deck("Gone");
    c = new_card(s.id, "q", "a");
    cid = jid(c);
    assert delete_deck(s.id);
    assert get_deck(s.id) is None;
    assert len([d for d in [root -->][?:Deck] if d.name == "Gone"]) == 0;
    assert not isinstance(jobj(cid), Card);
    assert not delete_deck(s.id);
}

test "endpoints refuse callers who are not logged in" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_decks", json={}).status_code == 401;
        assert client.post("/function/create_deck", json={"name": "x"}).status_code == 401;
    } finally {
        client.close();
    }
}

test "each user sees and changes only their own decks" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "pass-word-123");
        made = call(client, "create_deck", {"name": "Spanish"});
        did = made["id"];
        call(client, "add_card", {"deck_id": did, "front": "hola", "back": "hello"});
        client.register_user("bob", "pass-word-456");
        assert call(client, "list_decks", {}) == [];
        assert call(client, "get_deck", {"deck_id": did}) is None;
        assert call(client, "deck_cards", {"deck_id": did}) == [];
        assert call(client, "add_card", {"deck_id": did, "front": "x", "back": "y"}) is None;
        assert call(client, "delete_deck", {"deck_id": did}) is False;
        assert call(client, "create_deck", {"name": "Spanish"}) is not None;
        client.login("alice", "pass-word-123");
        mine = call(client, "list_decks", {});
        assert [(d["name"], d["cards"]) for d in mine] == [("Spanish", 1)];
        assert [c["front"] for c in call(client, "deck_cards", {"deck_id": did})] == ["hola"];
    } finally {
        client.close();
    }
}
