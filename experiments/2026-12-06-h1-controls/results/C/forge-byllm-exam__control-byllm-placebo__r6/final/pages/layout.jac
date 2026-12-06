import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "fontFamily": "system-ui, sans-serif", "backgroundColor": "#fafaf8"}}>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #e0e0e0", "backgroundColor": "white"}}>
            <div style={{"maxWidth": "800px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0", "fontSize": "1.25rem"}}>Feedback Log</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={{"padding": "0.5rem 1rem", "backgroundColor": "#f5f5f5", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
