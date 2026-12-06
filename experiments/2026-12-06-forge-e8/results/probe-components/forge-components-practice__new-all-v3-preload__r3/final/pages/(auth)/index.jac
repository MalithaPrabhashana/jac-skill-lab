import from "@jac/runtime" { Link, Outlet, useParams, useNavigate, useLocation, jacIsLoggedIn, jacLogout }
import from store { Player, add_player, list_players, increment_score, reset_player_score, remove_player }

def:pub ScoreboardPage -> JsxPage {
    has players: list[Player] = [],
        playerName: str = "",
        error: str = "";

    can with [True] entry { load(); }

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
            error = "Could not add player";
            return;
        }
        error = "";
        playerName = "";
        await load();
    }

    async def addPoint(id: str) {
        await increment_score(id);
        await load();
    }

    async def resetScore(id: str) {
        await reset_player_score(id);
        await load();
    }

    async def deletePlayer(id: str) {
        await remove_player(id);
        await load();
    }

    pageStyle: dict[str, str] = {"padding": "2rem", "maxWidth": "1200px", "margin": "0 auto"};
    addFormStyle: dict[str, str] = {"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "marginBottom": "2rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"};
    h2Style: dict[str, str] = {"marginTop": "0", "color": "#2c3e50"};
    formStyle: dict[str, str] = {"display": "flex", "gap": "0.5rem"};
    inputFormStyle: dict[str, str] = {"flex": "1", "padding": "0.75rem", "fontSize": "1rem", "border": "1px solid #ddd", "borderRadius": "4px"};
    addBtnStyle: dict[str, str] = {"padding": "0.75rem 1.5rem", "fontSize": "1rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};
    errorStyle: dict[str, str] = {"color": "#e74c3c", "marginTop": "0.5rem"};
    gridStyle: dict[str, str] = {"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "1.5rem"};
    cardStyle: dict[str, str] = {"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "textAlign": "center"};
    playerNameStyle: dict[str, str] = {"margin": "0 0 1rem 0", "color": "#2c3e50", "fontSize": "1.3rem"};
    scoreStyle: dict[str, str] = {"fontSize": "3rem", "fontWeight": "bold", "color": "#3498db", "marginBottom": "1.5rem"};
    buttonGroupStyle: dict[str, str] = {"display": "flex", "gap": "0.5rem", "marginBottom": "0.5rem"};
    pointBtnStyle: dict[str, str] = {"flex": "1", "padding": "0.75rem", "fontSize": "1.5rem", "backgroundColor": "#27ae60", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"};
    resetBtnStyle: dict[str, str] = {"flex": "1", "padding": "0.75rem", "fontSize": "0.9rem", "backgroundColor": "#f39c12", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};
    removeBtnStyle: dict[str, str] = {"width": "100%", "padding": "0.5rem", "fontSize": "0.9rem", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"};
    emptyStyle: dict[str, str] = {"textAlign": "center", "padding": "2rem", "color": "#7f8c8d", "fontSize": "1.1rem"};

    <div style={pageStyle}>
        <div style={addFormStyle}>
            <h2 style={h2Style}>Add a Player</h2>
            <form onSubmit={addPlayer} style={formStyle}>
                <input placeholder="Player name" value={playerName}
                    onChange={lambda (e: ChangeEvent) { playerName = e.target.value; error = ""; }}
                    style={inputFormStyle}/>
                <button type="submit" style={addBtnStyle}>Add Player</button>
            </form>
            {error and <p style={errorStyle}>{error}</p>}
        </div>

        <div style={gridStyle}>
            {[
                <div key={jid(p)} style={cardStyle}>
                    <h3 style={playerNameStyle}>{p.name}</h3>

                    <div style={scoreStyle}>{p.score}</div>

                    <div style={buttonGroupStyle}>
                        <button onClick={lambda { addPoint(jid(p)); }} style={pointBtnStyle}>+1</button>

                        <button onClick={lambda { resetScore(jid(p)); }} style={resetBtnStyle}>Reset</button>
                    </div>

                    <button onClick={lambda { deletePlayer(jid(p)); }} style={removeBtnStyle}>Remove</button>
                </div>
                for p in players
            ]}
        </div>

        {len(players) == 0 and <div style={emptyStyle}>No players yet. Add one to get started!</div>}
    </div>
}
