import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"fontFamily": "system-ui, -apple-system, sans-serif", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        {loggedIn and <nav style={{"marginBottom": "20px", "paddingBottom": "10px", "borderBottom": "1px solid #ddd", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1 style={{"margin": "0", "fontSize": "20px"}}>Guest Message Triage</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }} style={{"padding": "8px 16px", "background": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer"}}>Log out</button>
        </nav>}
        <Outlet/>
    </div>
}
