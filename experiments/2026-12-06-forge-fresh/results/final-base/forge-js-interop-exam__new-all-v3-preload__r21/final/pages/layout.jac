import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"minHeight": "100vh", "backgroundColor": "#f5f5f5"}}>
        {loggedIn and <nav style={{"backgroundColor": "#333", "color": "white", "padding": "1rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0", "fontSize": "1.5rem"}}>📔 My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"backgroundColor": "#666", "color": "white", "border": "none", "padding": "0.5rem 1rem", "cursor": "pointer", "borderRadius": "4px"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
