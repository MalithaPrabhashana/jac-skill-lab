import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "",
        password: str = "",
        loggedInUser: str = "";

    nav = useNavigate();

    async def logIn {
        if not username.strip() or not password.strip() {
            return;
        }
        loggedInUser = username.strip();
        localStorage.setItem("currentUser", username.strip());
        nav("/");
    }

    can with entry {
        stored: str | None = None;
        stored = localStorage.getItem("currentUser");
        if stored and stored != "" {
            nav("/");
        }
    }

    <div style={{"display": "flex", "justifyContent": "center", "alignItems": "center", "minHeight": "calc(100vh - 200px)"}}>
        <div style={{"background": "white", "padding": "2rem", "borderRadius": "8px", "boxShadow": "0 2px 8px rgba(0,0,0,0.1)", "width": "100%", "maxWidth": "400px"}}>
            <h1 style={{"textAlign": "center", "marginTop": "0", "color": "#2c3e50"}}>
                📖 Recipe Box
            </h1>
            <p style={{"textAlign": "center", "color": "#7f8c8d", "marginTop": "0"}}>
                Enter a username to get started
            </p>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" { logIn(); }
                    }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                    type="text"/>
            </div>
            <div style={{"marginBottom": "1rem"}}>
                <input placeholder="Password (optional)" type="password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    onKeyPress={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" { logIn(); }
                    }}
                    style={{"width": "100%", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}/>
            </div>
            <button onClick={lambda { logIn(); }} style={{"width": "100%", "padding": "0.75rem", "background": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}>
                Continue
            </button>
            <p style={{"fontSize": "0.85rem", "color": "#7f8c8d", "marginTop": "1rem", "marginBottom": "0"}}>
                💡 Demo mode: Use any username to get started. Recipe data is stored per user.
            </p>
        </div>
    </div>
}
