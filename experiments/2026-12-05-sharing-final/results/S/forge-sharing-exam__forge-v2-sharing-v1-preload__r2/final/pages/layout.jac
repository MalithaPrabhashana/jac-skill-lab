import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        <header>
            <h1>📖 Recipe Box</h1>
            {loggedIn and <nav>
                <Link to="/">My Recipes</Link>
                <Link to="/shared">Shared with Me</Link>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </nav>}
        </header>
        <main>
            <Outlet/>
        </main>
    </div>
}
