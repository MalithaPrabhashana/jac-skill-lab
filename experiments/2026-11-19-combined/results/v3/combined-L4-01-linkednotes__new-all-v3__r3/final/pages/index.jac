import from "@jac/runtime" { useNavigate }

def:pub RootPage -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/notes"); }

    <div></div>
}
