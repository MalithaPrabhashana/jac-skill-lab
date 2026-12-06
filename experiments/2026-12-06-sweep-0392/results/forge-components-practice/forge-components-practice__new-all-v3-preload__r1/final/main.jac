import from store { Player, add_player, list_players, increment_player, reset_player, remove_player }

def:pub app -> JsxElement {
    has players: list[Player] = [],
        playerName: str = "",
        error: str = "";

    can with entry {
        load_players();
    }

    async def load_players {
        players = await list_players();
    }

    async def add_new_player(e: FormEvent) {
        e.preventDefault();
        result: Player | None = None;
        result = await add_player(playerName);
        if result is None {
            error = "Failed to add player";
            return;
        }
        error = "";
        playerName = "";
        await load_players();
    }

    async def add_point(id: str) {
        await increment_player(id);
        await load_players();
    }

    async def reset_score(id: str) {
        await reset_player(id);
        await load_players();
    }

    async def delete_player(id: str) {
        await remove_player(id);
        await load_players();
    }

    <div style={dict(padding="20px", fontFamily="system-ui, -apple-system, sans-serif", maxWidth="1200px", margin="0 auto")}>
        <h1 style={dict(marginBottom="30px")}>🎮 Game Night Scoreboard</h1>
        <form onSubmit={add_new_player} style={dict(marginBottom="30px", display="flex", gap="10px")}>
            <input
                placeholder="Enter player name"
                value={playerName}
                onChange={lambda (e: ChangeEvent) { playerName = e.target.value; }}
                style={dict(flex="1", padding="12px", borderRadius="4px", border="1px solid #ddd", fontSize="16px")}
            />
            <button type="submit" style={dict(padding="12px 24px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="16px", fontWeight="bold")}>Add Player</button>
        </form>
        {error and <p style={dict(color="#ff4444")}>{error}</p>}
        <div style={dict(display="grid", gridTemplateColumns="repeat(auto-fit, minmax(250px, 1fr))", gap="20px")}>
            {[
                <div key={jid(p)} style={dict(border="2px solid #2196F3", borderRadius="8px", padding="20px", backgroundColor="#f9f9f9", boxShadow="0 2px 8px rgba(0,0,0,0.1)")}>
                    <h2 style={dict(margin="0 0 15px 0")}>{p.name}</h2>
                    <div style={dict(fontSize="48px", fontWeight="bold", color="#2196F3", marginBottom="20px", textAlign="center")}>{p.score}</div>
                    <div style={dict(display="grid", gridTemplateColumns="1fr 1fr", gap="10px", marginBottom="10px")}>
                        <button onClick={lambda { add_point(jid(p)); }} style={dict(padding="12px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer", fontWeight="bold")}>+1</button>
                        <button onClick={lambda { reset_score(jid(p)); }} style={dict(padding="12px", backgroundColor="#FF9800", color="white", border="none", borderRadius="4px", cursor="pointer", fontWeight="bold")}>Reset</button>
                    </div>
                    <button onClick={lambda { delete_player(jid(p)); }} style={dict(width="100%", padding="10px", backgroundColor="#ff4444", color="white", border="none", borderRadius="4px", cursor="pointer")}>Remove</button>
                </div>
                for p in players
            ]}
        </div>
        {len(players) == 0 and <p style={dict(textAlign="center", color="#999", marginTop="40px", fontSize="18px")}>No players yet. Add one to get started!</p>}
    </div>
}
