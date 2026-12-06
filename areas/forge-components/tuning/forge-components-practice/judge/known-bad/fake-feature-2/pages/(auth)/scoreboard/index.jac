import from store { PlayerSummary, add_player, list_players }

def:pub PlayerCard(player: PlayerSummary) -> JsxElement {
    has scoreRef: Ref[int] = Ref(0),
        renderTick: float = 0,
        timerRef: Ref[any] = Ref(None);

    if not timerRef.current {
        timerRef.current = setInterval(lambda { renderTick = Date.now(); }, 400);
    }

    def bump {
        scoreRef.current = scoreRef.current + 1;
    }

    def reset_score {
        scoreRef.current = 0;
    }

    <li>
        <span>{player.name} - {scoreRef.current}</span>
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
