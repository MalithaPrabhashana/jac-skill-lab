import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    styles = {
        "container": {"fontFamily": "system-ui, sans-serif", "minHeight": "100vh", "backgroundColor": "#fafaf8"},
        "nav": {"backgroundColor": "#2d3436", "color": "white", "padding": "1rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center"},
        "navTitle": {"fontSize": "1.5rem", "fontWeight": "bold"},
        "navLinks": {"display": "flex", "gap": "1rem", "alignItems": "center"},
        "link": {"color": "white", "textDecoration": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "transition": "background-color 0.2s", "cursor": "pointer"},
        "logoutBtn": {"padding": "0.5rem 1rem", "backgroundColor": "#d63031", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"},
    };

    <div style={styles["container"]}>
        {loggedIn and <nav style={styles["nav"]}>
            <div style={styles["navTitle"]}>🍳 Recipe Box</div>
            <div style={styles["navLinks"]}>
                <Link to="/" style={styles["link"]}>My Recipes</Link>
                <Link to="/shared" style={styles["link"]}>Shared with Me</Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={styles["logoutBtn"]}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
