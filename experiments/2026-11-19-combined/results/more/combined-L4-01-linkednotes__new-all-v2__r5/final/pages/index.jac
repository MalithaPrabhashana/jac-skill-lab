import from "@jac/runtime" { useNavigate }

def:pub IndexPage -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/notes"); }

    <div></div>
}
