import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div>
        {loggedIn and <nav style={{"display": "flex", "gap": "16px", "alignItems": "center", "padding": "12px 24px", "borderBottom": "1px solid #ddd"}}>
            <Link to="/">My Notes</Link>
            <Link to="/ask">Ask AI</Link>
            <button style={{"marginLeft": "auto"}} onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <main style={{"maxWidth": "760px", "margin": "0 auto", "padding": "24px"}}>
            <Outlet/>
        </main>
    </div>
}
