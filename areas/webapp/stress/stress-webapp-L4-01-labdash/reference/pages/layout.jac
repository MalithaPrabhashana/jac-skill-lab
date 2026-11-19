import from "@jac/runtime" { Outlet, Link }

def:pub Shell -> JsxLayout {
    <div>
        <header>
            <Link to="/">Experiments</Link>
            {" "}
            <Link to="/areas">Areas</Link>
        </header>
        <style>{".track{display:inline-block;width:240px;margin:0 8px}.bar{display:block;height:14px;background:#2a78d6}.row{display:flex;align-items:center}.label{width:140px}"}</style>
        <main><Outlet /></main>
    </div>
}
