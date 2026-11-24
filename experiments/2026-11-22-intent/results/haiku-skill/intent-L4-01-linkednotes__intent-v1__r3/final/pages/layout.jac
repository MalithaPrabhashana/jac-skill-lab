import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={dict(fontFamily="system-ui, sans-serif", maxWidth="1200px", margin="0 auto", padding="20px")}>
        {loggedIn and <nav style={dict(marginBottom="30px", paddingBottom="20px", borderBottom="1px solid #ddd")}>
            <Link to="/" style={dict(marginRight="20px", fontSize="18px", fontWeight="bold")}>📝 LinkedNotes</Link>
            <Link to="/" style={dict(marginRight="20px")}>Home</Link>
            <Link to="/notes/new" style={dict(marginRight="20px")}>New Note</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}
                style={dict(padding="8px 16px")}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
