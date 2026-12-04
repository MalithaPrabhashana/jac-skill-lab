import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "borderBottom": "1px solid #ddd", "paddingBottom": "10px"}}>
            <div style={{"display": "flex", "gap": "15px", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>📖 Recipe Box</h1>
                <Link to="/" style={{"textDecoration": "none", "color": "inherit"}}>My Recipes</Link>
                <Link to="/shared" style={{"textDecoration": "none", "color": "inherit"}}>Shared with Me</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{"marginLeft": "auto", "padding": "8px 12px"}}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
