import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacLogout, jacIsLoggedIn }

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry { loggedIn = jacIsLoggedIn(); }

    <div style={{minHeight: "100vh", backgroundColor: "#f5f5f5"}}>
        {loggedIn and <nav style={{
            borderBottom: "1px solid #ddd",
            padding: "12px 20px",
            marginBottom: "20px",
            backgroundColor: "#fff",
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center"
        }}>
            <h2 style={{margin: 0}}>Customer Feedback Analyzer</h2>
            <button onClick={lambda { jacLogout(); loggedIn = False; nav("/login"); }}>
                Log out
            </button>
        </nav>}
        <div style={{maxWidth: "900px", margin: "0 auto", padding: "0 20px"}}>
            <Outlet/>
        </div>
    </div>
}
