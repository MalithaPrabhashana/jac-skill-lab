"""Shared layout: navigation shown on every page."""

import from "@jac/runtime" { Outlet, Link }

def:pub Shell -> JsxLayout {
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
