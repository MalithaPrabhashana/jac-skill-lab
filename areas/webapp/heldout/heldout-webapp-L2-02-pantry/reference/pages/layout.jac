import from "@jac/runtime" { Link, Outlet }

def:pub Shell -> JsxLayout {
    <div>
        <nav>
            <Link to="/">All items</Link> | <Link to="/low">Running low</Link>
        </nav>
        <main><Outlet /></main>
    </div>
}
