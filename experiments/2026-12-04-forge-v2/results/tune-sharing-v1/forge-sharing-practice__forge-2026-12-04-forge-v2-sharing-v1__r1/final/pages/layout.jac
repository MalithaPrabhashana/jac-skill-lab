import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, sans-serif", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <Link to="/" style={{"marginRight": "20px"}}>📄 Documents</Link>
            <Link to="/shared" style={{"marginRight": "20px"}}>📤 Shared with Me</Link>
            <button onClick={lambda { jacLogout(); localStorage.removeItem("username"); loggedIn = False; nav("/login"); }}
                style={{"float": "right"}}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
