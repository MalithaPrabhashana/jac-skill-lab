import from store { Player, add_player, list_players, update_score, reset_player_score }

def:pub ScoreboardPage -> JsxPage {
    has players: list[Player] = [],
        playerName: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        players = await list_players();
    }

    async def addPlayer(e: FormEvent) {
        e.preventDefault();
        made: Player | None = None;
        made = await add_player(playerName);
        if made is None {
            error = "Invalid name";
            return;
        }
        error = "";
        playerName = "";
        await load();
    }

    async def addPoint(id: str) {
        await update_score(id, 1);
        await load();
    }

    async def resetScore(id: str) {
        await reset_player_score(id);
        await load();
    }

    <div style={{ maxWidth: "1000px", margin: "0 auto", fontFamily: "system-ui, sans-serif" }}>
        <div style={{ marginBottom: "30px" }}>
            <form onSubmit={addPlayer} style={{ display: "flex", gap: "10px", marginBottom: "20px" }}>
                <input placeholder="Enter player name" value={playerName}
                    onChange={lambda (e: ChangeEvent) { playerName = e.target.value; }}
                    style={{ flex: 1, padding: "10px", fontSize: "16px", border: "1px solid #ccc", borderRadius: "4px" }}/>
                <button type="submit"
                    style={{ padding: "10px 20px", fontSize: "16px", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Add Player
                </button>
            </form>
            {error and <p style={{ color: "red" }}>{error}</p>}
        </div>

        {len(players) == 0 and <p style={{ textAlign: "center", color: "#666", fontSize: "18px" }}>No players yet. Add one to get started!</p>}

        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))", gap: "20px" }}>
            {[
                <div key={jid(p)} style={{
                    border: "2px solid #2196F3",
                    borderRadius: "8px",
                    padding: "20px",
                    textAlign: "center",
                    background: "#f9f9f9",
                    boxShadow: "0 2px 4px rgba(0,0,0,0.1)"
                }}>
                    <h2 style={{ margin: "0 0 20px 0", color: "#2196F3" }}>{p.name}</h2>
                    <div style={{ fontSize: "48px", fontWeight: "bold", margin: "20px 0", color: "#333" }}>
                        {p.score}
                    </div>
                    <div style={{ display: "flex", gap: "10px", flexDirection: "column" }}>
                        <button onClick={lambda { addPoint(jid(p)); }}
                            style={{ padding: "12px", fontSize: "18px", fontWeight: "bold", background: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                            + Point
                        </button>
                        <button onClick={lambda { resetScore(jid(p)); }}
                            style={{ padding: "12px", fontSize: "16px", background: "#FF9800", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                            Reset
                        </button>
                    </div>
                </div>
                for p in players
            ]}
        </div>
    </div>
}
