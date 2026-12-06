import from store { PlayerSummary, add_player, list_players }

def:pub PlayerCard(player: PlayerSummary, score: int, on_bump: any, on_reset: any) -> JsxElement {
    <li>
        <span>{player.name} - {score}</span>
        <button onClick={lambda { on_bump(); }}>+1</button>
        <button onClick={lambda { on_reset(player.id); }}>Reset</button>
    </li>
}

def:pub ScoreboardPage -> JsxPage {
    has players: list[PlayerSummary] = [],
        scores: dict[str, int] = {},
        name: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        players = await list_players();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: PlayerSummary | None = None;
        made = await add_player(name);
        if made is None {
            error = "Could not add player";
            return;
        }
        error = "";
        name = "";
        await load();
    }

    def bump {
        # Meant to add a point to the player whose button was clicked, but a point
        # gets added to every player on the board instead.
        next_scores: dict[str, int] = {};
        for p in players {
            next_scores[p.id] = scores.get(p.id, 0) + 1;
        }
        scores = next_scores;
    }

    def reset_score(player_id: str) {
        next_scores: dict[str, int] = dict(scores);
        next_scores[player_id] = 0;
        scores = next_scores;
    }

    <div>
        <h1>Game night scoreboard</h1>
        <form onSubmit={add}>
            <input
                value={name}
                placeholder="Player name"
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
            />
            <button type="submit">Add player</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<PlayerCard
                player={p}
                score={scores.get(p.id, 0)}
                on_bump={bump}
                on_reset={reset_score}
                key={p.id}
            /> for p in players]}
        </ul>
        {<p>No players yet.</p> if not players else None}
    </div>
}
