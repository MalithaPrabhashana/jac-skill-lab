import from "@jac/runtime" { Outlet }

def:pub RootLayout -> JsxLayout {
    <div className="page">
        <Outlet />
    </div>
}
