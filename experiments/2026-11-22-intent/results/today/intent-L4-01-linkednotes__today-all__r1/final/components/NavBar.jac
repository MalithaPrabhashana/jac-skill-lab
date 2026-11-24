import from "@jac/runtime" { Link, useLocation, useNavigate, jacLogout }

def:pub NavBar -> JsxElement {
    location = useLocation();
    nav = useNavigate();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    <div className="topbar">
        <span className="topbar-brand">LinkedNotes</span>
        <div className="topbar-links">
            <Link to="/notes" className={"active" if location.pathname[:6] == "/notes" else ""}>
                Notes
            </Link>
            <Link to="/ask" className={"active" if location.pathname == "/ask" else ""}>
                Ask AI
            </Link>
            <button onClick={doLogout}>Log out</button>
        </div>
    </div>
}
