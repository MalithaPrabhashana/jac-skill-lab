import from "@jac/runtime" { Link, useNavigate, jacLogout }

def:pub NavBar -> JsxElement {
    nav = useNavigate();

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    <header className="navbar">
        <div className="navbar-inner">
            <Link to="/notes" className="brand">LinkedNotes</Link>
            <nav className="nav-links">
                <Link to="/notes">Notes</Link>
                <Link to="/ask">Ask AI</Link>
                <button onClick={handleLogout}>Log out</button>
            </nav>
        </div>
    </header>
}
