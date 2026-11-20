import from "@jac/runtime" { useNavigate }

def:pub IndexPage -> JsxPage {
    nav = useNavigate();

    can with entry { nav("/people"); }

    <div></div>
}
