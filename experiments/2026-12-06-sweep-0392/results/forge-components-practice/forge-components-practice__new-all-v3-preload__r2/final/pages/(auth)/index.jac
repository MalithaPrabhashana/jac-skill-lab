import from store { Player, add_player, list_players, add_point, reset_player }

def:pub Scoreboard -> JsxPage {
    has players: list[Player] = [],
        playerName: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        players = await list_players();
    }

    async def addPlayer(e: FormEvent) {
        e.preventDefault();
        if not playerName.strip() {
            error = "Player name cannot be empty";
            return;
        }

        made: Player | None = None;
        made = await add_player(playerName);

        if made is None {
            error = "Failed to add player";
            return;
        }

        error = "";
        playerName = "";
        await load();
    }

    async def addPointToPlayer(playerId: str) {
        await add_point(playerId);
        await load();
    }

    async def resetPlayerScore(playerId: str) {
        await reset_player(playerId);
        await load();
    }

    <div style={{ padding: "2rem", maxWidth: "1200px", margin: "0 auto" }}>
        <div style={{ marginBottom: "2rem", backgroundColor: "white", padding: "1.5rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
            <form onSubmit={addPlayer} style={{ display: "flex", gap: "1rem" }}>
                <input
                    type="text"
                    placeholder="Enter player name..."
                    value={playerName}
                    onChange={lambda (e: ChangeEvent) { playerName = e.target.value; }}
                    style={{ flex: "1", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", fontSize: "1rem" }}
                    maxLength={30}
                />
                <button type="submit" style={{ padding: "0.75rem 1.5rem", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "500" }}>Add Player</button>
            </form>
            {error and <p style={{ color: "#e74c3c", marginTop: "1rem", marginBottom: "0" }}>{error}</p>}
        </div>

        {<div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(250px, 1fr))", gap: "1.5rem" }}>
            {[
                <div key={jid(p)} style={{ backgroundColor: "white", borderRadius: "8px", padding: "1.5rem", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", textAlign: "center", display: "flex", flexDirection: "column", alignItems: "center" }}>
                    <h2 style={{ margin: "0 0 1rem 0", color: "#2c3e50", fontSize: "1.3rem" }}>{p.name}</h2>
                    <div style={{ fontSize: "3rem", fontWeight: "bold", color: "#3498db", marginBottom: "1rem" }}>{p.score}</div>
                    <div style={{ display: "flex", gap: "0.75rem", width: "100%" }}>
                        <button
                            onClick={lambda { addPointToPlayer(jid(p)); }}
                            style={{ flex: "1", padding: "0.75rem", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "500" }}
                        >
                            +1 Point
                        </button>
                        <button
                            onClick={lambda { resetPlayerScore(jid(p)); }}
                            style={{ flex: "1", padding: "0.75rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "500" }}
                        >
                            Reset
                        </button>
                    </div>
                </div>
                for p in players
            ]}
        </div> if len(players) > 0 else <div style={{ padding: "3rem", textAlign: "center", color: "#666", fontSize: "1.1rem" }}>
            <p>No players yet. Add one to get started!</p>
        </div>}
    </div>
}
