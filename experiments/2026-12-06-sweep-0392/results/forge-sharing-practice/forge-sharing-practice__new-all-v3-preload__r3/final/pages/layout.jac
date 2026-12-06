import from "@jac/runtime" {
    Link,
    Outlet,
    useNavigate,
    useLocation
}

def:pub Shell -> JsxLayout {
    has username: str = "";

    nav = useNavigate();
    loc = useLocation();

    can with [loc.pathname] entry {
        stored_username: str | None = localStorage.getItem("username");
        username = stored_username if stored_username else "";
    }

    <div style={{ padding: "20px" }}>
        <div style={{ marginBottom: "20px", borderBottom: "1px solid #ccc", paddingBottom: "10px" }}>
            <h1>📄 Shared Documents</h1>
            {username and <div style={{ display: "flex", gap: "10px", alignItems: "center", justifyContent: "space-between" }}>
                <Link to="/" style={{ textDecoration: "none", color: "blue" }}>Home</Link>
                <span style={{ color: "#666" }}>User: {username}</span>
                <button onClick={lambda {
                    localStorage.removeItem("username");
                    username = "";
                    nav("/login");
                }}>Log out</button>
            </div>}
        </div>
        <Outlet/>
    </div>
}
