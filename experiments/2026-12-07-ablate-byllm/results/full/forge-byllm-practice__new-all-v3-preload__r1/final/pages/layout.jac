import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        <header style={{"padding": "20px", "backgroundColor": "#f5f5f5", "borderBottom": "1px solid #ddd"}}>
            <div style={{"maxWidth": "800px", "margin": "0 auto", "display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>Briefly</h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}>Log out</button>}
            </div>
        </header>
        <main style={{"flex": "1", "padding": "20px", "maxWidth": "800px", "margin": "0 auto", "width": "100%"}}>
            <Outlet/>
        </main>
    </div>
}
