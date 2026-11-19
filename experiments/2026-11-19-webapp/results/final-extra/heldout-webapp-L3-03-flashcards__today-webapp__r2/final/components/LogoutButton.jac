import from "@jac/runtime" { jacLogout, useNavigate }

def:pub LogoutButton -> JsxElement {
    nav = useNavigate();

    def handle_logout {
        jacLogout();
        nav("/login");
    }

    <button type="button" onClick={handle_logout}>Log out</button>
}
