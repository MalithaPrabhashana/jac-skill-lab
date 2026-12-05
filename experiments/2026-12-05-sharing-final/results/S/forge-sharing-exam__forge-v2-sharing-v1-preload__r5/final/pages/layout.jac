import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();

    <div style={{paddingTop: "20px", paddingBottom: "20px", paddingLeft: "20px", paddingRight: "20px"}}>
        {loggedIn and <nav style={{marginBottom: "20px", borderBottom: "1px solid #ccc", paddingBottom: "10px"}}>
            <Link to="/" style={{marginRight: "15px"}}>My Recipes</Link>
            <Link to="/shared" style={{marginRight: "15px"}}>Shared With Me</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
