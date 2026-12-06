import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    divStyle: dict[str, str] = {"minHeight": "100vh", "backgroundColor": "#f5f5f5", "fontFamily": "system-ui, -apple-system, sans-serif"};
    navStyle: dict[str, str] = {"backgroundColor": "#2c3e50", "color": "white", "padding": "1rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center"};
    linkStyle: dict[str, str] = {"color": "white", "textDecoration": "none", "fontSize": "1.5rem", "fontWeight": "bold"};
    btnStyle: dict[str, str] = {"backgroundColor": "#e74c3c", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"};

    <div style={divStyle}>
        {loggedIn and <nav style={navStyle}>
            <Link to="/" style={linkStyle}>Scoreboard</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={btnStyle}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
