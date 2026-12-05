import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{ padding: "20px" }}>
        {loggedIn and <nav style={{ marginBottom: "20px", paddingBottom: "10px", borderBottom: "1px solid #ccc" }}>
            <Link to="/" style={{ marginRight: "15px" }}>Recipes</Link>
            <Link to="/recipe/new" style={{ marginRight: "15px" }}>New Recipe</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{ marginLeft: "auto" }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
