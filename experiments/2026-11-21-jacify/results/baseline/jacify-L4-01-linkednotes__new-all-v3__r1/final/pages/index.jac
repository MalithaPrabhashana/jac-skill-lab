import from "@jac/runtime" { useNavigate, jacIsLoggedIn }

def:pub RootPage -> JsxPage {
    nav = useNavigate();

    can with entry {
        dest: str = "/notes" if jacIsLoggedIn() else "/login";
        nav(dest);
    }

    <div></div>
}
