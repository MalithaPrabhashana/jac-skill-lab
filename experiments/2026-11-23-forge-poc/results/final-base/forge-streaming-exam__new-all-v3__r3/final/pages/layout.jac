import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout, useNavigate }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{"display": "flex", "minHeight": "100vh", "fontFamily": "system-ui, -apple-system, sans-serif"}}>
        {loggedIn and <nav style={{"padding": "20px", "borderRight": "1px solid #ccc", "width": "250px", "overflowY": "auto"}}>
            <h2>Study Stream</h2>
            <Link to="/" style={{"display": "block", "marginBottom": "10px"}}>
                <strong>New Question</strong>
            </Link>
            <hr/>
            <small>Recent Questions</small>
            <div id="history" style={{"marginTop": "10px", "fontSize": "0.9em"}}></div>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{"marginTop": "20px", "width": "100%"}}>
                Log out
            </button>
        </nav>}
        <div style={{"flex": 1, "padding": "20px"}}>
            <Outlet/>
        </div>
    </div>
}
