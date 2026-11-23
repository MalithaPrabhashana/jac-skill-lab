import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        darkMode: bool = False;

    loc = useLocation();
    nav = useNavigate();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
        saved: str | None = None;
        saved = localStorage.getItem("darkMode");
        if saved { darkMode = saved == "true"; }
    }

    async def logout_and_redirect {
        jacLogout();
        loggedIn = False;
        nav("/login");
    }

    def toggle_dark_mode {
        darkMode = not darkMode;
        value: str = "true" if darkMode else "false";
        localStorage.setItem("darkMode", value);
    }

    bgColor: str = "#1a1a1a" if darkMode else "#ffffff";
    textColor: str = "#ffffff" if darkMode else "#000000";
    navBg: str = "#2a2a2a" if darkMode else "#f5f5f5";
    navBorder: str = "#444" if darkMode else "#ddd";
    btnBg: str = "#444" if darkMode else "#ddd";
    btnColor: str = "#fff" if darkMode else "#000";

    <div style={{"backgroundColor": bgColor, "color": textColor, "minHeight": "100vh", "transition": "all 0.3s"}}>
        {loggedIn and <nav style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "padding": "1rem", "backgroundColor": navBg, "borderBottom": "1px solid " + navBorder}}>
            <Link to="/" style={{"textDecoration": "none", "color": textColor, "fontWeight": "bold"}}>📋 My Tasks</Link>
            <div style={{"display": "flex", "gap": "1rem"}}>
                <button onClick={lambda { toggle_dark_mode(); }} style={{"padding": "0.5rem 1rem", "background": btnBg, "color": btnColor, "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    {"☀️" if darkMode else "🌙"}
                </button>
                <button onClick={lambda { logout_and_redirect(); }} style={{"padding": "0.5rem 1rem", "background": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
