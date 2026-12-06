import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        {loggedIn and <nav style={{"padding": "1rem", "backgroundColor": "#f0f0f0", "borderBottom": "1px solid #ddd"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>My Journal</h1>
                <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>Log out</button>
            </div>
        </nav>}
        <main style={{"flex": "1", "padding": "2rem", "maxWidth": "800px", "margin": "0 auto", "width": "100%"}}>
            <Outlet/>
        </main>
    </div>
}
