import from "@jac/runtime" { Outlet, Link, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    <div>
        <nav>
            <Link to="/">Courses</Link> <Link to="/due">Due</Link>
            {jacIsLoggedIn() and <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>}
        </nav>
        <main><Outlet/></main>
    </div>
}
