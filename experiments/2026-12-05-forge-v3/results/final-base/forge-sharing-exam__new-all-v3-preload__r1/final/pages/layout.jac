import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }
import from state { currentUsername }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", backgroundColor: "#f5f5f5" }}>
        {loggedIn and <nav style={{ backgroundColor: "#2c3e50", color: "white", padding: "1rem", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
            <div style={{ maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <Link to="/" style={{ color: "white", textDecoration: "none", fontSize: "1.5rem", fontWeight: "bold" }}>
                    🍳 Recipe Box
                </Link>
                <button onClick={lambda {
                    currentUsername = "";
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ padding: "0.5rem 1rem", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
