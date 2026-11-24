import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict[str, str]({"fontFamily": "system-ui, sans-serif", "maxWidth": "1200px", "margin": "0 auto", "padding": "20px"})}>
        {loggedIn and <nav style={dict[str, str]({"marginBottom": "30px", "borderBottom": "2px solid #ccc", "paddingBottom": "15px"})}>
            <div style={dict[str, str]({"display": "flex", "justifyContent": "space-between", "alignItems": "center"})}>
                <Link to="/" style={dict[str, str]({"fontSize": "24px", "fontWeight": "bold", "textDecoration": "none", "color": "#333"})}>
                    📝 LinkedNotes
                </Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                    style={dict[str, str]({"padding": "8px 16px", "cursor": "pointer", "borderRadius": "4px", "border": "1px solid #ccc", "background": "white"})}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
