"""Shared shell: navigation bar wrapping every page."""

import from "@jac/runtime" { Outlet, Link }

def:pub Shell -> JsxLayout {
    <div>
        <nav>
            <Link to="/">Recipes</Link>
            {" "}
            <Link to="/new">New recipe</Link>
        </nav>
        <main>
            <Outlet />
        </main>
    </div>
}
