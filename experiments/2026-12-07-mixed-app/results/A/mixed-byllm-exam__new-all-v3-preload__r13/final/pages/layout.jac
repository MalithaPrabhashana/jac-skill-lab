import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"display": "flex", "flexDirection": "column", "minHeight": "100vh"}}>
        <header style={{"backgroundColor": "#f0f0f0", "padding": "1rem", "borderBottom": "1px solid #ddd"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1>Team Inbox</h1>
                {loggedIn and <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}>Log out</button>}
            </div>
        </header>
        <main style={{"flex": "1", "padding": "1rem"}}>
            <Outlet/>
        </main>
    </div>
}
