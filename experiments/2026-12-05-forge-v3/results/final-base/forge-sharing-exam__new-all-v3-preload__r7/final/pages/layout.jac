import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    def doLogout {
        jacLogout();
        localStorage.removeItem("recipebox_username");
        loggedIn = False;
        nav("/login");
    }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        {loggedIn and <nav style={{ backgroundColor: "#333", color: "white", padding: "1rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
            <div>
                <Link to="/" style={{ color: "white", textDecoration: "none", fontSize: "1.5rem", fontWeight: "bold" }}>
                    🍳 RecipeBox
                </Link>
            </div>
            <button onClick={lambda { doLogout(); }}
                style={{ padding: "0.5rem 1rem", backgroundColor: "#555", color: "white", border: "none", cursor: "pointer", borderRadius: "4px" }}>
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
