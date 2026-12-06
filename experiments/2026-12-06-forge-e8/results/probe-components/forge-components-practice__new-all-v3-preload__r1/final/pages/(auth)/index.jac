import from "@jac/runtime" { Link }
import from store { Player, add_player, list_players, add_point, reset_player }

def:pub Home -> JsxPage {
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
            error = "Player name cannot be empty";
            return;
        }
        error = "";
        playerName = "";
        await load();
    }

    async def addPoint(id: str) {
        ok: bool = False;
        ok = await add_point(id);
        if ok {
            await load();
        }
    }

    async def resetScore(id: str) {
        ok: bool = False;
        ok = await reset_player(id);
        if ok {
            await load();
        }
    }

    <div style={{"padding": "20px"}}>
        <h1 style={{"textAlign": "center"}}>Game Night Scoreboard</h1>

        <div style={{"marginBottom": "30px", "maxWidth": "400px", "margin": "30px auto"}}>
            <form onSubmit={addPlayer}>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <input placeholder="Player name" value={playerName}
                        onChange={lambda (e: ChangeEvent) { playerName = e.target.value; }}
                        style={{"flex": "1", "padding": "10px", "fontSize": "16px", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                    <button type="submit"
                        style={{"padding": "10px 20px", "fontSize": "16px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Add Player
                    </button>
                </div>
            </form>
            {error and <p style={{"color": "red", "marginTop": "10px"}}>{error}</p>}
        </div>

        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(200px, 1fr))", "gap": "20px", "maxWidth": "1000px", "margin": "0 auto"}}>
            {[
                <div key={jid(p)} style={{"padding": "20px", "border": "2px solid #2196F3", "borderRadius": "8px", "textAlign": "center", "backgroundColor": "#f0f8ff", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)"}}>
                    <h2 style={{"margin": "0 0 10px 0", "fontSize": "24px", "color": "#1976D2"}}>{p.name}</h2>
                    <div style={{"fontSize": "48px", "fontWeight": "bold", "color": "#2196F3", "margin": "10px 0"}}>{p.score}</div>
                    <div style={{"display": "flex", "gap": "10px", "justifyContent": "center"}}>
                        <button onClick={lambda { addPoint(jid(p)); }}
                            style={{"flex": "1", "padding": "10px", "fontSize": "16px", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                            +1 Point
                        </button>
                        <button onClick={lambda { resetScore(jid(p)); }}
                            style={{"flex": "1", "padding": "10px", "fontSize": "16px", "backgroundColor": "#ff9800", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                            Reset
                        </button>
                    </div>
                </div>
                for p in players
            ]}
        </div>

        {len(players) == 0 and <p style={{"textAlign": "center", "color": "#999", "marginTop": "40px", "fontSize": "18px"}}>No players yet. Add one to get started!</p>}
    </div>
}
