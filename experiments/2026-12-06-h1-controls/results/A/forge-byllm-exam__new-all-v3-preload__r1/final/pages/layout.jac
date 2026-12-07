import from "@jac/runtime" { Outlet, useNavigate, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    can with [loggedIn] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{"padding": "20px", "fontFamily": "sans-serif"}}>
        {loggedIn and <div style={{"marginBottom": "20px", "borderBottom": "1px solid #ccc", "paddingBottom": "10px"}}>
            <button onClick={lambda {
                jacLogout();
                loggedIn = False;
                nav("/login");
            }} style={{"padding": "8px 16px", "background": "#f0f0f0", "border": "1px solid #999", "borderRadius": "4px", "cursor": "pointer"}}>
                Log out
            </button>
        </div>}
        <Outlet/>
    </div>
}
