import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{minHeight: "100vh", backgroundColor: "#f5f5f5"}}>
        {loggedIn and <nav style={{
            backgroundColor: "#2c3e50",
            color: "white",
            padding: "1rem",
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center"
        }}>
            <div style={{fontSize: "1.5rem", fontWeight: "bold"}}>StudyStream</div>
            <button
                onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}
                style={{
                    backgroundColor: "#e74c3c",
                    color: "white",
                    border: "none",
                    padding: "0.5rem 1rem",
                    borderRadius: "4px",
                    cursor: "pointer"
                }}
            >
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
