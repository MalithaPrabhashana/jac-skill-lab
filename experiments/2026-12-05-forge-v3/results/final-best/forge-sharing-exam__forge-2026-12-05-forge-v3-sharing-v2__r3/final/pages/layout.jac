import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"}}>
        <header style={{"borderBottom": "2px solid #ddd", "paddingBottom": "20px", "marginBottom": "20px"}}>
            <h1>Recipe Box</h1>
            {loggedIn and <nav style={{"display": "flex", "gap": "15px"}}>
                <Link to="/">My Recipes</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"cursor": "pointer", "padding": "8px 16px", "backgroundColor": "#ff4444", "color": "white", "border": "none", "borderRadius": "4px"}}>Log Out</button>
            </nav>}
        </header>
        <Outlet/>
    </div>
}
