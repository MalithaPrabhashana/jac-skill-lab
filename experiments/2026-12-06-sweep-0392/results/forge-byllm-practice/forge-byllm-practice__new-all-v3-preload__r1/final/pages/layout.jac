import from "@jac/runtime" { Outlet, useLocation, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();
    nav_instance = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <div style={{"borderBottom": "1px solid #ddd", "paddingBottom": "10px", "marginBottom": "20px", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0"}}>📝 Text Summarizer</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav_instance("/login"); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Log out</button>
        </div>}
        <Outlet/>
    </div>
}
