import from "@jac/runtime" { Link, Outlet, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    loc = useLocation();

    can with [loc.pathname] entry {
        loggedIn = jacIsLoggedIn();
    }

    <div style={{fontFamily: "system-ui", maxWidth: "900px", margin: "0 auto", padding: "20px"}}>
        {loggedIn and <nav style={{marginBottom: "20px", paddingBottom: "20px", borderBottom: "1px solid #ccc"}}>
            <div style={{display: "flex", justifyContent: "space-between", alignItems: "center"}}>
                <h1 style={{margin: "0"}}>📝 Keep Notes</h1>
                <button onClick={lambda {
                    jacLogout();
                    loggedIn = False;
                }} style={{padding: "8px 16px", cursor: "pointer"}}>
                    Log out
                </button>
            </div>
        </nav>}
        <Outlet/>
    </div>
}
