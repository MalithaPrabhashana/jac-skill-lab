import from "@jac/runtime" { Outlet }
import from ..components.NavBar { NavBar }

def:pub Shell -> JsxLayout {
    <div>
        <NavBar/>
        <Outlet/>
    </div>
}
