import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ "display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui, sans-serif" }}>
        <header style={{ "background": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ddd" }}>
            <div style={{ "display": "flex", "justifyContent": "space-between", "alignItems": "center" }}>
                <h1 style={{ "margin": "0", "fontSize": "1.5rem" }}>📚 Study Stream</h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ "background": "#666", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer" }}>
                    Log out
                </button>}
            </div>
        </header>
        <main style={{ "flex": "1", "overflowY": "auto" }}>
            <Outlet/>
        </main>
    </div>
}
