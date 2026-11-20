"""Pronet - shared nav shown on every authenticated page."""

import from "@jac/runtime" { Link, jacLogout, useNavigate }

def:pub NavBar() -> JsxElement {
    nav = useNavigate();

    def handle_logout() {
        jacLogout();
        nav("/login");
    }

    <nav>
        <Link to="/people">People</Link>
        <Link to="/jobs">Jobs</Link>
        <button onClick={handle_logout}>Log out</button>
    </nav>
}
