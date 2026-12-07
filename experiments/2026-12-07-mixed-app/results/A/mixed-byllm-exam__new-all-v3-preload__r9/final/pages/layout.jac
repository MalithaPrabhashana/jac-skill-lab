import from "@jac/runtime" { Link, Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();

    <div style={dict(padding="20px")}>
        {loggedIn and <nav style={dict(marginBottom="20px", borderBottom="1px solid #ccc", paddingBottom="10px")}>
            <Link to="/" style={dict(marginRight="20px")}>Inbox</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={dict(background="none", border="1px solid #ccc", padding="5px 10px", cursor="pointer", borderRadius="4px")}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
