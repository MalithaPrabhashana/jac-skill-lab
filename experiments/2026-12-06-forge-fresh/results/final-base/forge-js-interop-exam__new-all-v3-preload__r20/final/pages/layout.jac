import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    styles = {
        "container": {"fontFamily": "system-ui, -apple-system, sans-serif", "minHeight": "100vh", "backgroundColor": "#f5f5f5"},
        "header": {"backgroundColor": "#fff", "borderBottom": "1px solid #ddd", "padding": "1rem", "display": "flex", "justifyContent": "space-between", "alignItems": "center", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"},
        "title": {"margin": "0", "fontSize": "1.5rem", "color": "#333"},
        "logoutBtn": {"padding": "0.5rem 1rem", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "0.9rem"}
    };

    <div style={styles["container"]}>
        {loggedIn and <nav style={styles["header"]}>
            <h1 style={styles["title"]}>📔 My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={styles["logoutBtn"]}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
