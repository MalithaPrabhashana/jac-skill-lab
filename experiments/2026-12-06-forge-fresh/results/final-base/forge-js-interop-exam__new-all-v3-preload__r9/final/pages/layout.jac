import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0", "fontSize": "1.5rem"}}>📔 My Journal</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "0.5rem 1rem", "cursor": "pointer"}}>
                Log out
            </button>
        </nav>}
        <div style={{"flex": "1", "overflow": "auto"}}>
            <Outlet/>
        </div>
    </div>
}
