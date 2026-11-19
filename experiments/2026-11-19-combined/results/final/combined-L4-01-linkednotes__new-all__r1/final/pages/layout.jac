import from "@jac/runtime" { Outlet, useNavigate, jacLogout, jacIsLoggedIn }

def:pub Shell -> JsxLayout {
    nav = useNavigate();
    loggedIn: bool = jacIsLoggedIn();

    <div>
        {loggedIn and <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>}
        <Outlet/>
    </div>
}
