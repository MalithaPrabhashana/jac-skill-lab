import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav style={{"padding": "10px 20px", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between"}}>
            <Link to="/" style={{"color": "blue", "textDecoration": "none"}}>Home</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"background": "none", "border": "none", "color": "blue", "cursor": "pointer", "textDecoration": "underline"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
