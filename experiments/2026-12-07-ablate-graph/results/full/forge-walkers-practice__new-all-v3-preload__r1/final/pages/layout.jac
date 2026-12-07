import from "@jac/runtime" { Link, Outlet, useNavigate, useLocation, jacIsLoggedIn, jacLogout }

def:pub Shell -> JsxLayout {
    <div style={dict(fontFamily="sans-serif", margin="0", padding="0")}>
        <nav style={dict(backgroundColor="#2c3e50", color="white", padding="1rem", display="flex", justifyContent="space-between", alignItems="center")}>
            <Link to="/" style={dict(color="white", textDecoration="none", fontSize="1.5rem", fontWeight="bold")}>Trip Planner</Link>
        </nav>
        <Outlet/>
    </div>
}
