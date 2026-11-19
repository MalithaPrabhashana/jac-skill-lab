import from "@jac/runtime" { Link, Outlet }

def:pub Shell -> JsxLayout {
    <div class="app">
        <header class="topbar">
            <Link to="/">Experiments</Link>
            <Link to="/areas">Areas</Link>
        </header>
        <main class="content">
            <Outlet/>
        </main>
    </div>
}
