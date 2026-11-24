import from "@jac/runtime" {
    Link,
    Outlet,
    useNavigate,
    useLocation,
    jacIsLoggedIn,
    jacLogout
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{
        "minHeight": "100vh",
        "backgroundColor": "#f5f5f5"
    }}>
        {loggedIn and <nav style={{
            "backgroundColor": "#2c3e50",
            "color": "white",
            "padding": "1rem",
            "display": "flex",
            "justifyContent": "space-between",
            "alignItems": "center"
        }}>
            <Link to="/" style={{"color": "white", "textDecoration": "none", "fontSize": "1.2rem"}}>
                📚 StudyStream
            </Link>
            <button
                onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}
                style={{
                    "padding": "0.5rem 1rem",
                    "backgroundColor": "#e74c3c",
                    "color": "white",
                    "border": "none",
                    "borderRadius": "4px",
                    "cursor": "pointer"
                }}
            >
                Log out
            </button>
        </nav>}
        <Outlet/>
    </div>
}
