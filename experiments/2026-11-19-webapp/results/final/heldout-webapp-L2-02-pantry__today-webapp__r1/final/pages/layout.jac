import from "@jac/runtime" { Outlet, Link }

def:pub Layout -> JsxLayout {
    <div>
        <nav>
            <Link to="/">All items</Link>
            {" "}
            <Link to="/low">Running low</Link>
        </nav>
        <main>
            <Outlet />
        </main>
    </div>
}
