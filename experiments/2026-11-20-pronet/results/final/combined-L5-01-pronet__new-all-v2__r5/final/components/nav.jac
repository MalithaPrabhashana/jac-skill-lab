import from "@jac/runtime" { Link, useNavigate, jacLogout }

def:pub NavBar -> JsxElement {
    nav = useNavigate();

    <nav>
        <Link to="/people">People</Link>
        <Link to="/jobs">Jobs</Link>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
    </nav>
}
