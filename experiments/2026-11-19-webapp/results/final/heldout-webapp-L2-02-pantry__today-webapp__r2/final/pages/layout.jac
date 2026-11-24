import from "@jac/runtime" { Outlet, Link }

def:pub Shell -> JsxLayout {
    <div>
        <nav>
            <Link to="/">All items</Link>
            <Link to="/low">Running low</Link>
        </nav>
        <Outlet />
    </div>
}
