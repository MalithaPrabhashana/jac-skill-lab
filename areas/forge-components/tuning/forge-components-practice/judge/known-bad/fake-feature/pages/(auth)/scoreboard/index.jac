import from store { PlayerSummary, add_player, list_players }

def:pub PlayerCard(player: PlayerSummary) -> JsxElement {
    has score: int = 0,
        display_score: int = 0;

    def bump {
        score = score + 1;
        display_score = score;
    }

    def reset_score {
        display_score = 0;
    }

    <li>
        <span>{player.name} - {display_score}</span>
        <button onClick={lambda { bump(); }}>+1</button>
        <button onClick={lambda { reset_score(); }}>Reset</button>
    </li>
}

def:pub ScoreboardPage -> JsxPage {
    has players: list[PlayerSummary] = [],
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
            {[<PlayerCard player={p} key={p.id} /> for p in players]}
        </ul>
        {<p>No players yet.</p> if not players else None}
    </div>
}
