import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{minHeight: "100vh", display: "flex", flexDirection: "column"}}>
        {loggedIn and <nav style={{
            padding: "1rem",
            borderBottom: "1px solid #ddd",
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center"
        }}>
            <Link to="/" style={{textDecoration: "none", color: "inherit"}}>
                <h1 style={{margin: 0, fontSize: "1.5rem"}}>📚 Study Helper</h1>
            </Link>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{padding: "0.5rem 1rem", cursor: "pointer"}}>
                Log out
            </button>
        </nav>}
        <div style={{flex: 1, padding: "2rem"}}>
            <Outlet/>
        </div>
    </div>
}
