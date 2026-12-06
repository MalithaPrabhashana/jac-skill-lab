import from store { Player, add_player, list_players, increment_player, reset_player }

def:pub Scoreboard -> JsxPage {
    has players: list[Player] = [],
        playerName: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        players = await list_players();
    }

    async def addPlayer {
        if not playerName.strip() {
            error = "Player name cannot be empty";
            return;
        }
        made = await add_player(playerName);
        if made is None {
            error = "Could not add player";
            return;
        }
        error = "";
        playerName = "";
        await load();
    }

    async def incrementScore(id: str) {
        await increment_player(id);
        await load();
    }

    async def resetScore(id: str) {
        await reset_player(id);
        await load();
    }

    <div>
        <div>
            <input placeholder="Player name" value={playerName}
                onChange={lambda (e: ChangeEvent) { playerName = e.target.value; }}/>
            <button onClick={lambda { addPlayer(); }}>Add Player</button>
        </div>
        {error and <p>{error}</p>}
        <div>
            {[
                <div key={jid(p)}>
                    <h2>{p.name}</h2>
                    <p>Score: {p.score}</p>
                    <button onClick={lambda { incrementScore(jid(p)); }}>+1</button>
                    <button onClick={lambda { resetScore(jid(p)); }}>Reset</button>
                </div>
                for p in players
            ]}
        </div>
    </div>
}
