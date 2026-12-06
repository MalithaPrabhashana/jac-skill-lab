import from "@jac/runtime" { Outlet, useNavigate, jacLogout }

def:pub Shell -> JsxLayout {
    nav = useNavigate();

    <div>
        <h1>Bakery Feedback</h1>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
        <Outlet/>
    </div>
}
