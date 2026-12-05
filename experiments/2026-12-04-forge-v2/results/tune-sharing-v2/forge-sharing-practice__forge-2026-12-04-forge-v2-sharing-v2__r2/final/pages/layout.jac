import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{minHeight: "100vh", backgroundColor: "#fafafa"}}>
        {loggedIn and <nav style={{
            backgroundColor: "#fff",
            borderBottom: "1px solid #e0e0e0",
            padding: "1rem",
            marginBottom: "1rem"
        }}>
            <div style={{maxWidth: "1200px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center"}}>
                <Link to="/" style={{textDecoration: "none", color: "#000", fontSize: "1.25rem", fontWeight: "bold"}}>
                    📄 SharedDocs
                </Link>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{
                    padding: "0.5rem 1rem",
                    backgroundColor: "#ff6b6b",
                    color: "#fff",
                    border: "none",
                    borderRadius: "4px",
                    cursor: "pointer"
                }}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
