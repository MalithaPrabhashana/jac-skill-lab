node Player {
    has name: str,
        score: int = 0;
}

def:pub add_player(name: str) -> Player | None {
    if not name.strip() { return None; }
    return root ++> Player(name=name.strip(), score=0);
}

def:pub list_players -> list[Player] {
    return [root -->][?:Player];
}

def:pub increment_player(player_id: str) -> bool {
    for p in [root -->][?:Player] {
        if jid(p) == player_id {
            p.score = p.score + 1;
            return True;
        }
    }
    return False;
}

def:pub reset_player(player_id: str) -> bool {
    for p in [root -->][?:Player] {
        if jid(p) == player_id {
            p.score = 0;
            return True;
        }
    }
    return False;
}

def:pub remove_player(player_id: str) -> bool {
    for p in [root -->][?:Player] {
        if jid(p) == player_id {
            del p;
            return True;
        }
    }
    return False;
}
