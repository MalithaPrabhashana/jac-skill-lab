import from "@jac/runtime" { Link, Outlet }

def:pub Shell -> JsxLayout {
    <div style={{ fontFamily: "system-ui" }}>
        <Outlet/>
    </div>
}
