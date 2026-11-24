import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        {loggedIn and <nav style={{"padding": "1rem", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#333", "fontSize": "1.2rem", "fontWeight": "bold"}}>StudyStream</Link>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}>Log out</button>
        </nav>}
        <div style={{"flex": "1", "overflow": "auto"}}>
            <Outlet/>
        </div>
    </div>
}
