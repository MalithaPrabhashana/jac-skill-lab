import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px", fontFamily: "system-ui, sans-serif" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "15px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "15px" }}>My Recipes</Link>
            {loggedIn and <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{ padding: "5px 15px" }}>Log out</button>}
        </nav>}
        <Outlet/>
    </div>
}
