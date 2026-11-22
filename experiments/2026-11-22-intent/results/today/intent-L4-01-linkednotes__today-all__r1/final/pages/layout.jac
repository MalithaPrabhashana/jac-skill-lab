import from "@jac/runtime" { Outlet }

def:pub RootLayout -> JsxLayout {
    <div className="app-shell">
        <Outlet />
    </div>
}
