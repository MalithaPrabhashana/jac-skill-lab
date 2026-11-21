import from "@jac/runtime" { useNavigate, jacIsLoggedIn }

def:pub Home -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/notes" if jacIsLoggedIn() else "/login"); }

    <div></div>
}
