import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        <header style={{"backgroundColor": "#2c3e50", "color": "white", "padding": "1rem"}}>
            <div style={{"maxWidth": "1200px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Guest Message Triage</h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"padding": "0.5rem 1rem", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>}
            </div>
        </header>
        <main style={{"flex": "1", "padding": "2rem", "maxWidth": "1200px", "margin": "0 auto", "width": "100%"}}>
            <Outlet/>
        </main>
    </div>
}
