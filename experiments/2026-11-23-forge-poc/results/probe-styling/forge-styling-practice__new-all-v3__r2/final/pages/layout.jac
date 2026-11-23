import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        darkMode: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
        if loggedIn and localStorage.getItem("darkMode") {
            darkMode = localStorage.getItem("darkMode") == "true";
        }
    }

    async def toggleDarkMode {
        darkMode = not darkMode;
        localStorage.setItem("darkMode", str(darkMode).lower());
    }

    navigateFunc = useNavigate();
    bgColor: str = "#1a1a1a" if darkMode else "#ffffff";
    textColor: str = "#ffffff" if darkMode else "#000000";
    buttonBgColor: str = "#333" if darkMode else "#eee";
    buttonTextColor: str = "#fff" if darkMode else "#000";

    <div style={{"backgroundColor": bgColor, "color": textColor, "minHeight": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        {<nav style={{"padding": "1rem", "borderBottom": "1px solid #ccc", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <div>
                <Link to="/" style={{"marginRight": "2rem", "color": darkMode and "#64b5f6" or "#1976d2", "textDecoration": "none"}}>Tasks</Link>
            </div>
            <div style={{"display": "flex", "gap": "1rem", "alignItems": "center"}}>
                <button onClick={lambda { toggleDarkMode(); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer", "backgroundColor": buttonBgColor, "color": buttonTextColor, "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    {darkMode and "☀️ Light" or "🌙 Dark"}
                </button>
                <button onClick={lambda { jacLogout(); loggedIn = False; navigateFunc("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer", "backgroundColor": "#d32f2f", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    Log out
                </button>
            </div>
        </nav> if loggedIn else <></>}
        <div style={{"padding": "2rem"}}>
            <Outlet/>
        </div>
    </div>
}
