import from "@jac/runtime" { Link, Outlet, useLocation, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = False,
        currentUser: str = "";

    nav = useLocation();
    navigate = useNavigate();

    can with [nav.pathname] entry {
        stored: str | None = None;
        stored = localStorage.getItem("currentUser");
        if stored and stored != "" {
            loggedIn = True;
            currentUser = stored;
        } else {
            loggedIn = False;
        }
    }

    <div style={{"minHeight": "100vh", "background": "#f5f5f5"}}>
        <header style={{"background": "#2c3e50", "color": "white", "padding": "1rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <div style={{"maxWidth": "1200px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <Link to="/" style={{"fontSize": "1.5rem", "fontWeight": "bold", "color": "white", "textDecoration": "none"}}>
                    📖 Recipe Box
                </Link>
                {loggedIn and <div style={{"display": "flex", "alignItems": "center", "gap": "1rem"}}>
                    <span style={{"color": "white"}}>👤 {currentUser}</span>
                    <button onClick={lambda {
                        localStorage.removeItem("currentUser");
                        loggedIn = False;
                        navigate("/login");
                    }} style={{"padding": "0.5rem 1rem", "background": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Log out
                    </button>
                </div>}
            </div>
        </header>
        <main style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem 1rem"}}>
            <Outlet/>
        </main>
    </div>
}
