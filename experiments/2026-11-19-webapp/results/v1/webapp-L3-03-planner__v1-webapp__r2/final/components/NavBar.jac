import from "@jac/runtime" { Link, useNavigate, jacIsLoggedIn, jacLogout }

def:pub NavBar -> JsxElement {
    nav = useNavigate();
    loggedIn = jacIsLoggedIn();

    def logOut {
        jacLogout();
        nav("/login");
    }

    <nav>
        <Link to="/">Courses</Link>
        <Link to="/due">Due</Link>
        {loggedIn and <button onClick={lambda { logOut(); }}>Log out</button>}
    </nav>
}
