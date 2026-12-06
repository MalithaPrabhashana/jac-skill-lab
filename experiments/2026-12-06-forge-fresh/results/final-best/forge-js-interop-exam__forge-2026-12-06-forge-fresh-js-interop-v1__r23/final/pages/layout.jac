import from "@jac/runtime" { Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div>
        {loggedIn and <nav style={{"padding": "1em", "borderBottom": "1px solid #ccc"}}>
            <div style={{"display": "flex", "justifyContent": "spaceBetween", "alignItems": "center"}}>
                <h1 style={{"margin": "0"}}>My Journal</h1>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                    nav("/login");
                }}>Log out</button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
