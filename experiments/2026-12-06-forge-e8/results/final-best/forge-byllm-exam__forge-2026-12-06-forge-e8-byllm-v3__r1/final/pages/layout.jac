import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "sans-serif"}}>
        {loggedIn and <nav style={{"padding": "10px", "borderBottom": "1px solid #ddd", "marginBottom": "20px"}}>
            <Link to="/">Feedback Log</Link>
            {" | "}
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"background": "none", "border": "none", "color": "blue", "cursor": "pointer", "textDecoration": "underline"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
