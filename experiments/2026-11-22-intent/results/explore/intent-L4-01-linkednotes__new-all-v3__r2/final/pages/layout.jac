import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

glob topbarStyle: dict[str, object] = {
    "display": "flex", "alignItems": "center", "gap": "24px",
    "padding": "14px 24px", "borderBottom": "1px solid #e2e2e2",
    "background": "#ffffff"
};
glob brandStyle: dict[str, object] = {
    "fontWeight": "700", "fontSize": "18px", "color": "#1f2937",
    "textDecoration": "none", "marginRight": "auto"
};
glob navLinkStyle: dict[str, object] = {
    "marginRight": "16px", "color": "#374151", "textDecoration": "none"
};
glob logoutStyle: dict[str, object] = {
    "border": "1px solid #d1d5db", "background": "#fff", "borderRadius": "6px",
    "padding": "6px 12px", "cursor": "pointer", "color": "#374151"
};
glob contentStyle: dict[str, object] = {
    "maxWidth": "760px", "margin": "0 auto", "padding": "24px 16px 64px",
    "fontFamily": "system-ui, -apple-system, sans-serif", "color": "#1f2937"
};

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={ {"minHeight": "100vh", "background": "#f9fafb"} }>
        {loggedIn and <header style={topbarStyle}>
            <Link to="/" style={brandStyle}>LinkedNotes</Link>
            <nav>
                <Link to="/" style={navLinkStyle}>Notes</Link>
                <Link to="/ask" style={navLinkStyle}>Ask AI</Link>
            </nav>
            <button
                style={logoutStyle}
                onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                Log out
            </button>
        </header>}
        <main style={contentStyle}>
            <Outlet/>
        </main>
    </div>
}
