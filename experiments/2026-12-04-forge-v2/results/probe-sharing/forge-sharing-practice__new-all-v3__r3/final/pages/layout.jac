import from "@jac/runtime" {
    Link, Outlet, useNavigate, jacIsLoggedIn, jacLogout
}

def:pub Shell -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();

    <div style={{minHeight: "100vh", display: "flex", flexDirection: "column"}}>
        {loggedIn and <nav style={{
            backgroundColor: "#f5f5f5",
            padding: "1rem",
            borderBottom: "1px solid #ddd",
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center"
        }}>
            <Link to="/" style={{textDecoration: "none", color: "inherit", fontWeight: "bold"}}>
                📄 MyDocs
            </Link>
            <button onClick={lambda {
                jacLogout();
                nav("/login");
            }} style={{
                padding: "0.5rem 1rem",
                backgroundColor: "#dc3545",
                color: "white",
                border: "none",
                borderRadius: "4px",
                cursor: "pointer"
            }}>
                Log out
            </button>
        </nav>}
        {loggedIn and <div style={{flex: 1, padding: "2rem"}}>
            <Outlet/>
        </div>}
        {not loggedIn and <div style={{flex: 1}}>
            <Outlet/>
        </div>}
    </div>
}
