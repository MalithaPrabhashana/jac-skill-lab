import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ minHeight: "100vh", display: "flex", flexDirection: "column" }}>
        <header style={{ backgroundColor: "#f5f5f5", padding: "1rem", borderBottom: "1px solid #ddd" }}>
            <div style={{ maxWidth: "900px", margin: "0 auto", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <h1 style={{ margin: "0", fontSize: "1.5rem" }}>
                    {loggedIn and <Link to="/" style={{ textDecoration: "none", color: "inherit" }}>Briefly</Link>}
                    {not loggedIn and "Briefly"}
                </h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }} style={{ padding: "0.5rem 1rem", cursor: "pointer" }}>
                    Log out
                </button>}
            </div>
        </header>
        <main style={{ flex: "1", maxWidth: "900px", margin: "0 auto", width: "100%", padding: "2rem 1rem" }}>
            <Outlet/>
        </main>
    </div>
}
